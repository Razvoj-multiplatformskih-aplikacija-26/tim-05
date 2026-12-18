import 'package:api_contract/api_contract.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/podaci/lazna_baza.dart';
import 'package:mobile/podaci/lazni_podaci.dart';
import 'package:mobile/podaci/lokalno/lokalna_baza.dart';
import 'package:mobile/podaci/lokalno/lokalne_sesije.dart';
import 'package:mobile/podaci/lokalno/lokalni_izvor_pregleda.dart';
import 'package:mobile/widgeti/odbijene_operacije.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

import 'lokalne_sesije_test.dart' show TestServerSesija;
import 'test_slanje.dart';

final sat = FiksniSat(DateTime(2026, 12, 15, 11));
const uppsala = IdPonude('po-8');
const lisabon = IdPrijave('p-1');
final pismo = MotivacionoPismo.proveri('Uppsala me zanima zbog programa računarstva.').vrednostIliNull!;
final novoPismo = MotivacionoPismo.proveri('Lisabon me zanima zbog programa informatike i mora.').vrednostIliNull!;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late LokalnaBaza baza;
  late LaznaBaza naServeru;
  late PrekidivServer server;
  late TestSlanje slanje;
  late LokalniIzvorPregleda izvor;
  late SacuvajPrijavu sacuvaj;

  Future<Rezultat<Prijava>> serverPrimi(OperacijaPrijave operacija) async => switch (operacija) {
    NoviNacrt(:final idPrijave, :final idPonude, :final pismo, :final napomena) => naServeru.napravi(
      Prijava(
        id: idPrijave,
        idStudenta: pocetniKorisnik.id,
        idPonude: idPonude,
        motivacionoPismo: pismo,
        napomena: napomena,
        napravljena: sat.sada(),
      ),
    ),
    IzmenaNacrta(:final idPrijave, :final pismo, :final napomena) => () async {
      final trenutna = (await naServeru.prijava(idPrijave))!;
      return naServeru.sacuvaj(
        trenutna.copyWith(motivacionoPismo: pismo, napomena: () => napomena),
        iz: trenutna.stanje,
      );
    }(),
    PovlacenjePrijave(:final idPrijave) => () async {
      final trenutna = (await naServeru.prijava(idPrijave))!;
      return naServeru.sacuvaj(
        trenutna.copyWith(stanje: Povucena(kada: sat.sada())),
        iz: trenutna.stanje,
      );
    }(),
  };

  void vezaSeVrati() {
    server.bezVeze = false;
    slanje.odgovor = serverPrimi;
  }

  Future<SnimakPregleda> snimak() async => (await izvor.prati(pocetniKorisnik).first)!;

  Future<List<RedOperacijaData>> red() => baza.select(baza.redOperacija).get();

  setUp(() async {
    baza = LokalnaBaza(NativeDatabase.memory());
    naServeru = LaznaBaza(kasnjenje: Duration.zero);
    server = PrekidivServer(naServeru);
    slanje = TestSlanje();
    izvor = LokalniIzvorPregleda(
      baza: baza,
      ucitajPregled: UcitajPregled(ponude: naServeru, prijave: naServeru, studenti: naServeru, sat: sat),
      server: server,
      slanje: slanje,
      sat: sat,
    );
    sacuvaj = SacuvajPrijavu(ponude: naServeru, prijave: izvor, studenti: naServeru, sat: sat);
    await LokalneSesije(server: TestServerSesija(), baza: baza).prijavi(korisnickoIme: 'student1', lozinka: 'x');
    await izvor.osvezi(pocetniKorisnik);
    server.bezVeze = true;
  });
  tearDown(() => baza.close());

  test('nov nacrt bez mreze: odmah na telefonu, „ceka slanje", id (UUID v4) i kljuc nastaju na telefonu', () async {
    final rezultat = await sacuvaj(ko: pocetniKorisnik, idPonude: uppsala, pismo: pismo);
    await izvor.posalji();

    final nacrt = rezultat.vrednostIliNull!;
    expect(nacrt.stanje, isA<UPripremi>());
    expect(jeUuidV4(nacrt.id.vrednost), isTrue);
    final s = await snimak();
    expect(s.podaci.prijava(nacrt.id), nacrt);
    expect(s.cekaSlanje, {nacrt.id});
    final operacije = await red();
    expect(operacije.single.idPrijave, nacrt.id.vrednost);
    expect(jeUuidV4(operacije.single.kljuc), isTrue);
    expect(await naServeru.prijava(nacrt.id), isNull);
  });

  test('povratak veze: red posalje nacrt sa istim id-em i kljucem; id se ne menja, „ceka slanje" nestaje', () async {
    final nacrt = (await sacuvaj(ko: pocetniKorisnik, idPonude: uppsala, pismo: pismo)).vrednostIliNull!;
    await izvor.posalji();

    vezaSeVrati();
    await izvor.osvezi(pocetniKorisnik);

    expect(slanje.pokusaji.last.$1, isA<NoviNacrt>().having((o) => o.idPrijave, 'id', nacrt.id));
    expect({for (final p in slanje.pokusaji) p.$2}, hasLength(1));
    expect(await red(), isEmpty);
    expect((await naServeru.prijava(nacrt.id))?.motivacionoPismo.tekst, pismo.tekst);
    final s = await snimak();
    expect(s.cekaSlanje, isEmpty);
    expect(s.podaci.prijava(nacrt.id)?.stanje, isA<UPripremi>());
    expect([
      for (final p in s.podaci.prijaveStudenta)
        if (p.idPonude == uppsala && p.stanje is UPripremi) p,
    ], hasLength(1));
  });

  test('bez mreze vazi isto pravilo domena: druga prijava za istu ponudu se odbija, u redu ostaje jedna', () async {
    await sacuvaj(ko: pocetniKorisnik, idPonude: uppsala, pismo: pismo);
    final druga = await sacuvaj(ko: pocetniKorisnik, idPonude: uppsala, pismo: pismo);

    expect(druga.greskaIliNull, isA<VecPostojiPrijava>());
    expect(await red(), hasLength(1));
  });

  test('izmena nacrta bez mreze: odmah izmenjen na telefonu; posle povratka veze isto pismo na serveru', () async {
    final rezultat = await sacuvaj(ko: pocetniKorisnik, idPrijave: lisabon, pismo: novoPismo);
    await izvor.posalji();

    expect(rezultat.jeUspeh, isTrue);
    expect((await snimak()).podaci.prijava(lisabon)?.motivacionoPismo.tekst, novoPismo.tekst);
    expect((await red()).single.idPrijave, lisabon.vrednost);

    vezaSeVrati();
    await izvor.osvezi(pocetniKorisnik);

    expect(await red(), isEmpty);
    expect((await naServeru.prijava(lisabon))?.motivacionoPismo.tekst, novoPismo.tekst);
  });

  test('nov nacrt pa njegova izmena, oba bez mreže: salju se redom, na serveru vazi izmena', () async {
    final nacrt = (await sacuvaj(ko: pocetniKorisnik, idPonude: uppsala, pismo: pismo)).vrednostIliNull!;
    await sacuvaj(ko: pocetniKorisnik, idPrijave: nacrt.id, pismo: novoPismo);
    await izvor.posalji();
    expect(await red(), hasLength(2));

    slanje.pokusaji.clear();
    vezaSeVrati();
    await izvor.osvezi(pocetniKorisnik);

    expect([for (final p in slanje.pokusaji) p.$1.runtimeType], [NoviNacrt, IzmenaNacrta]);
    expect(await red(), isEmpty);
    expect((await naServeru.prijava(nacrt.id))?.motivacionoPismo.tekst, novoPismo.tekst);
    expect((await snimak()).podaci.prijava(nacrt.id)?.motivacionoPismo.tekst, novoPismo.tekst);
  });

  test('server odbije nov nacrt: izlazi iz reda, nestaje sa telefona, razlog ostaje do „U redu"', () async {
    final nacrt = (await sacuvaj(ko: pocetniKorisnik, idPonude: uppsala, pismo: pismo)).vrednostIliNull!;
    await izvor.posalji();

    server.bezVeze = false;
    slanje.odgovor = (operacija) async => const Neuspeh(VecPostojiPrijava());
    await izvor.osvezi(pocetniKorisnik);

    final s = await snimak();
    expect(s.podaci.prijava(nacrt.id), isNull);
    expect(s.cekaSlanje, isEmpty);
    expect(s.odbijene.single.operacija, isA<NoviNacrt>());
    expect(s.odbijene.single.razlog, isA<VecPostojiPrijava>());

    await izvor.osvezi(pocetniKorisnik);
    expect(slanje.pokusaji, hasLength(greaterThanOrEqualTo(2)));
    expect(slanje.pokusaji.where((p) => p.$1 is NoviNacrt).length, slanje.pokusaji.length);
    expect((await red()).single.problem, isNotNull);
  });

  test('radnja uz mrezu nad prijavom čija operacija čeka slanje (brisanje povucene): bez veze „nema veze"; uz vezu red prvo posalje povlacenje, pa se brise', () async {
    const tuWien = IdPrijave('p-2');
    await PovuciPrijavu(ponude: naServeru, prijave: izvor, sat: sat)(ko: pocetniKorisnik, id: tuWien);
    final obrisi = ObrisiPrijavu(ponude: naServeru, prijave: izvor);

    await expectLater(
      obrisi(ko: pocetniKorisnik, id: tuWien),
      throwsA(isA<GreskaRepozitorijuma>().having((g) => g.vrsta, 'vrsta', VrstaKvara.nemaVeze)),
    );
    expect((await snimak()).podaci.prijava(tuWien)?.stanje, isA<Povucena>());
    expect(await red(), hasLength(1));

    vezaSeVrati();
    final rezultat = await obrisi(ko: pocetniKorisnik, id: tuWien);

    expect(rezultat.jeUspeh, isTrue);
    expect(slanje.pokusaji.last.$1, const PovlacenjePrijave(tuWien));
    expect(await red(), isEmpty);
    expect(await naServeru.prijava(tuWien), isNull);
  });

  test('poruka o odbijenom novom nacrtu kaze grad iz ponude i razlog, iako nacrta vise nema na telefonu', () async {
    final podaci = await UcitajPregled(ponude: naServeru, prijave: naServeru, studenti: naServeru, sat: sat)(
      pocetniKorisnik,
    );
    final grad = podaci.univerzitet(podaci.ponuda(uppsala)!.idUniverziteta).grad;
    final odbijena = OdbijenaOperacija(
      kljuc: 'kljuc-1',
      operacija: NoviNacrt(const IdPrijave('nema-ga'), idPonude: uppsala, pismo: pismo),
      razlog: const VecPostojiPrijava(),
    );

    expect(
      OdbijeneOperacije.opis(odbijena, podaci),
      'Nacrt prijave ($grad) nije sačuvan. ${const VecPostojiPrijava().poruka}',
    );
  });

  test('slanje prijave i izmena poslate prijave rade samo uz mrezu: bez veze greska, nista u redu', () async {
    await expectLater(
      sacuvaj(ko: pocetniKorisnik, idPrijave: const IdPrijave('p-2'), pismo: novoPismo),
      throwsA(isA<GreskaRepozitorijuma>()),
    );
    await expectLater(
      izvor.napravi(
        Prijava(
          id: const IdPrijave('p-x'),
          idStudenta: pocetniKorisnik.id,
          idPonude: uppsala,
          motivacionoPismo: pismo,
          napravljena: sat.sada(),
          stanje: Poslata(kada: sat.sada()),
        ),
      ),
      throwsA(isA<GreskaRepozitorijuma>()),
    );
    expect(await red(), isEmpty);
  });
}

final class PrekidivServer implements PrijavaRepository {
  PrekidivServer(this._baza);

  final LaznaBaza _baza;
  var bezVeze = false;

  Future<T> _uz<T>(Future<T> Function() poziv) async {
    if (bezVeze) throw const GreskaRepozitorijuma('Server nije dostupan', vrsta: VrstaKvara.nemaVeze);
    return poziv();
  }

  @override
  Future<Prijava?> prijava(IdPrijave id) => _uz(() => _baza.prijava(id));

  @override
  Future<List<Prijava>> prijaveStudenta(IdKorisnika idStudenta) => _uz(() => _baza.prijaveStudenta(idStudenta));

  @override
  Future<List<Prijava>> prijaveNaPonudeUniverziteta(IdUniverziteta idUniverziteta) =>
      _uz(() => _baza.prijaveNaPonudeUniverziteta(idUniverziteta));

  @override
  Future<Rezultat<Prijava>> napravi(Prijava nova) => _uz(() => _baza.napravi(nova));

  @override
  Future<Rezultat<Prijava>> sacuvaj(Prijava nova, {required StanjePrijave iz}) =>
      _uz(() => _baza.sacuvaj(nova, iz: iz));

  @override
  Future<Rezultat<List<Prijava>>> potvrdiMesto(Prijava potvrdjena, {required List<Prijava> povucene}) =>
      _uz(() => _baza.potvrdiMesto(potvrdjena, povucene: povucene));

  @override
  Future<void> obrisi(IdPrijave id) => _uz(() => _baza.obrisi(id));
}
