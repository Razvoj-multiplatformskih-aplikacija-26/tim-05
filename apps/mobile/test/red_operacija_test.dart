import 'dart:io';

import 'package:domain/domain.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/podaci/lazna_baza.dart';
import 'package:mobile/podaci/lazni_podaci.dart';
import 'package:mobile/podaci/lokalno/lokalna_baza.dart';
import 'package:mobile/podaci/lokalno/lokalne_sesije.dart';
import 'package:mobile/podaci/lokalno/lokalni_izvor_pregleda.dart';
import 'package:use_cases/use_cases.dart';

import 'lokalne_sesije_test.dart' show TestServerSesija, marko;
import 'test_slanje.dart';

final sat = FiksniSat(DateTime(2026, 12, 15, 11));
const poslata = IdPrijave('p-2');
const naListi = IdPrijave('p-3');

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late LokalnaBaza baza;
  late LaznaBaza server;
  late TestSlanje slanje;
  late LokalneSesije sesije;
  late LokalniIzvorPregleda izvor;

  LokalniIzvorPregleda izvorNad(LokalnaBaza baza) => LokalniIzvorPregleda(
    baza: baza,
    ucitajPregled: UcitajPregled(ponude: server, prijave: server, studenti: server, sat: sat),
    server: server,
    slanje: slanje,
    sat: sat,
  );

  PovuciPrijavu povuci(LokalniIzvorPregleda izvor) => PovuciPrijavu(ponude: server, prijave: izvor, sat: sat);

  // Server primi povlačenje: kod njega prijava postaje povučena.
  Future<Rezultat<Prijava>> serverPrimi(OperacijaPrijave operacija) async {
    final naServeru = (await server.prijava(operacija.idPrijave))!;
    return server.sacuvaj(
      naServeru.copyWith(stanje: Povucena(kada: sat.sada())),
      iz: naServeru.stanje,
    );
  }

  Future<SnimakPregleda> snimak() async => (await izvor.prati(pocetniKorisnik).first)!;

  Future<List<RedOperacijaData>> red() => baza.select(baza.redOperacija).get();

  setUp(() async {
    baza = LokalnaBaza(NativeDatabase.memory());
    server = LaznaBaza(kasnjenje: Duration.zero);
    slanje = TestSlanje();
    sesije = LokalneSesije(server: TestServerSesija(), baza: baza);
    izvor = izvorNad(baza);
    await sesije.prijavi(korisnickoIme: 'student1', lozinka: 'x');
    await izvor.osvezi(pocetniKorisnik);
  });
  tearDown(() => baza.close());

  test('povlačenje bez mreže: odmah povučena na ekranu, uz „čeka slanje", u trajnom redu sa ključem', () async {
    final rezultat = await povuci(izvor)(ko: pocetniKorisnik, id: poslata);
    await izvor.posalji();

    expect(rezultat.vrednostIliNull?.stanje, isA<Povucena>());
    final s = await snimak();
    expect(s.podaci.prijava(poslata)?.stanje, isA<Povucena>());
    expect(s.cekaSlanje, {poslata});
    final operacije = await red();
    expect(operacije, hasLength(1));
    expect(
      operacije.single.kljuc,
      matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')),
    );
    expect(operacije.single.idKorisnika, pocetniKorisnik.id.vrednost);
    expect((await server.prijava(poslata))?.stanje, isA<Poslata>());
  });

  test('red šalje sam kada osvežavanje uspe; isti ključ u svakom pokušaju; jedan efekat', () async {
    await povuci(izvor)(ko: pocetniKorisnik, id: poslata);
    await izvor.posalji();
    await izvor.osvezi(pocetniKorisnik);

    slanje.odgovor = serverPrimi;
    await izvor.osvezi(pocetniKorisnik);

    expect(slanje.pokusaji.length, greaterThanOrEqualTo(3));
    expect({for (final p in slanje.pokusaji) p.$2}, hasLength(1));
    expect(await red(), isEmpty);
    final s = await snimak();
    expect(s.cekaSlanje, isEmpty);
    expect(s.podaci.prijava(poslata)?.stanje, isA<Povucena>());
    expect((await server.prijava(poslata))?.stanje, isA<Povucena>());
  });

  test('posle gašenja aplikacije operacija je i dalje u redu i šalje se pri sledećem pokretanju', () async {
    final dir = await Directory.systemTemp.createTemp('erasmusgo');
    addTearDown(() => dir.delete(recursive: true));
    final fajl = File('${dir.path}/erasmusgo.sqlite');
    final prva = LokalnaBaza(NativeDatabase(fajl));
    final prviIzvor = izvorNad(prva);
    await LokalneSesije(server: TestServerSesija(), baza: prva).prijavi(korisnickoIme: 'student1', lozinka: 'x');
    await prviIzvor.osvezi(pocetniKorisnik);
    await povuci(prviIzvor)(ko: pocetniKorisnik, id: poslata);
    await prviIzvor.posalji();
    await prva.close();

    slanje.odgovor = serverPrimi;
    final druga = LokalnaBaza(NativeDatabase(fajl));
    addTearDown(druga.close);
    await izvorNad(druga).osvezi(pocetniKorisnik);

    expect(await druga.select(druga.redOperacija).get(), isEmpty);
    expect((await server.prijava(poslata))?.stanje, isA<Povucena>());
  });

  test(
    'server odbije (koordinator je u međuvremenu odbio): razlog, ne šalje se ponovo, stanje sa servera; „U redu"',
    () async {
      final naServeru = (await server.prijava(poslata))!;
      final odbijena = Odbijena(odlucio: const IdKorisnika('k-1'), kada: sat.sada(), razlog: 'Popunjena mesta.');
      await server.sacuvaj(naServeru.copyWith(stanje: odbijena), iz: naServeru.stanje);
      slanje.odgovor = (operacija) async => Neuspeh(
        NedozvoljenPrelaz(
          iz: odbijena,
          u: Povucena(kada: sat.sada()),
        ),
      );

      await povuci(izvor)(ko: pocetniKorisnik, id: poslata);
      await izvor.posalji();

      var s = await snimak();
      expect(s.cekaSlanje, isEmpty);
      expect(s.odbijene, hasLength(1));
      expect(s.odbijene.single.operacija, const PovlacenjePrijave(poslata));
      expect(s.odbijene.single.razlog, isA<NedozvoljenPrelaz>().having((g) => g.iz, 'iz', isA<Odbijena>()));
      expect(s.podaci.prijava(poslata)?.stanje, odbijena);

      await izvor.osvezi(pocetniKorisnik);
      expect(slanje.pokusaji, hasLength(1));

      await izvor.potvrdiOdbijanje(s.odbijene.single.kljuc);
      s = await snimak();
      expect(s.odbijene, isEmpty);
      expect(await red(), isEmpty);
    },
  );

  test('prijava je istekla (401): red staje, operacija ostaje i čeka istog korisnika', () async {
    slanje.odgovor = (operacija) async =>
        throw const GreskaRepozitorijuma('Prijava je istekla', vrsta: VrstaKvara.sesijaIstekla);

    await povuci(izvor)(ko: pocetniKorisnik, id: poslata);
    await izvor.posalji();

    final operacije = await red();
    expect(operacije.single.problem, isNull);
    expect((await snimak()).cekaSlanje, {poslata});
  });

  test(
    'server ne prihvati zahtev (npr. 422 za ključ): operacija izlazi iz reda kao odbijena, bez ponovnog slanja',
    () async {
      slanje.odgovor = (operacija) async =>
          throw const GreskaRepozitorijuma('idempotency-key-reused', vrsta: VrstaKvara.odbijeno);

      await povuci(izvor)(ko: pocetniKorisnik, id: poslata);
      await izvor.posalji();
      await izvor.osvezi(pocetniKorisnik);

      final s = await snimak();
      expect(s.odbijene, hasLength(1));
      expect(s.odbijene.single.razlog, isNull);
      expect(slanje.pokusaji, hasLength(1));
    },
  );

  test(
    'samo za svog korisnika: posle odjave i prijave drugog ne šalje se i ne vidi se; kada se prvi vrati, šalje se',
    () async {
      await povuci(izvor)(ko: pocetniKorisnik, id: poslata);
      await izvor.posalji();
      await sesije.odjavi();
      expect(await red(), hasLength(1));

      slanje.odgovor = serverPrimi;
      final pre = slanje.pokusaji.length;
      await sesije.prijavi(korisnickoIme: 'student2', lozinka: 'x');
      await izvor.posalji();
      expect(slanje.pokusaji, hasLength(pre));
      expect(await izvor.prati(marko).first, isNull);

      await sesije.odjavi();
      await sesije.prijavi(korisnickoIme: 'student1', lozinka: 'x');
      await izvor.osvezi(pocetniKorisnik);

      expect(slanje.pokusaji, hasLength(pre + 1));
      expect(slanje.pokusaji.last.$2, slanje.pokusaji.first.$2);
      expect(await red(), isEmpty);
    },
  );

  test('osvežavanje sa servera ne prepisuje prijavu čija operacija čeka slanje', () async {
    await povuci(izvor)(ko: pocetniKorisnik, id: poslata);
    await izvor.posalji();

    await izvor.osvezi(pocetniKorisnik);

    expect((await snimak()).podaci.prijava(poslata)?.stanje, isA<Povucena>());
    expect((await server.prijava(poslata))?.stanje, isA<Poslata>());
  });

  test('redom: dok prva operacija ne prođe, druga se ne šalje; zatim obe, najstarija prva', () async {
    await povuci(izvor)(ko: pocetniKorisnik, id: poslata);
    await povuci(izvor)(ko: pocetniKorisnik, id: naListi);
    await izvor.posalji();
    expect({for (final p in slanje.pokusaji) p.$1.idPrijave}, {poslata});

    slanje.pokusaji.clear();
    slanje.odgovor = serverPrimi;
    await izvor.osvezi(pocetniKorisnik);

    expect([for (final p in slanje.pokusaji) p.$1.idPrijave], [poslata, naListi]);
    expect(await red(), isEmpty);
  });

  test('povlačenje već povučene prijave je ista namera: nijedna nova operacija u redu', () async {
    slanje.odgovor = serverPrimi;
    await povuci(izvor)(ko: pocetniKorisnik, id: poslata);
    await izvor.posalji();

    final drugi = await povuci(izvor)(ko: pocetniKorisnik, id: poslata);

    expect(drugi.jeUspeh, isTrue);
    expect(await red(), isEmpty);
    expect(slanje.pokusaji, hasLength(1));
  });

  test('nadogradnja baze sa verzije 2: tabela reda se doda, zapamćen korisnik i podaci ostaju', () async {
    final dir = await Directory.systemTemp.createTemp('erasmusgo');
    addTearDown(() => dir.delete(recursive: true));
    final fajl = File('${dir.path}/erasmusgo.sqlite');
    final stara = BazaVerzije2(NativeDatabase(fajl));
    await stara.into(stara.prijavljeniKorisnik).insert(PrijavljeniKorisnikCompanion.insert(id: 's-1', sadrzaj: '{}'));
    await stara.close();

    final nova = LokalnaBaza(NativeDatabase(fajl));
    addTearDown(nova.close);

    expect(await nova.select(nova.prijavljeniKorisnik).get(), hasLength(1));
    expect(await nova.select(nova.redOperacija).get(), isEmpty);
  });
}

class BazaVerzije2 extends LokalnaBaza {
  BazaVerzije2(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createTable(javniPodaci);
      await migrator.createTable(podaciStudenta);
      await migrator.createTable(sacuvanePrijave);
      await migrator.createTable(prijavljeniKorisnik);
    },
  );
}