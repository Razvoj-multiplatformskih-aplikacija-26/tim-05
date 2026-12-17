import 'dart:async';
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

import 'test_slanje.dart';

const marko = Korisnik(id: IdKorisnika('s-2'), korisnickoIme: 'student2', uloga: Uloga.student);

final class TestServerSesija implements SesijaRepository {
  bool odgovara = true;
  Korisnik? prijavljen = pocetniKorisnik;
  final _istekle = StreamController<void>.broadcast();

  void istekni() => _istekle.add(null);

  void _proveri() {
    if (!odgovara) throw const GreskaRepozitorijuma('Server nije dostupan', vrsta: VrstaKvara.nemaVeze);
  }

  @override
  Future<Korisnik?> prijavi({required String korisnickoIme, required String lozinka}) async {
    _proveri();
    return prijavljen = korisnickoIme == 'student2' ? marko : pocetniKorisnik;
  }

  @override
  Future<Korisnik?> trenutni() async {
    _proveri();
    return prijavljen;
  }

  @override
  Future<void> odjavi() async {
    _proveri();
    prijavljen = null;
  }

  @override
  Stream<void> get istekle => _istekle.stream;
}

final sat = FiksniSat(DateTime(2026, 12, 15, 10));

void main() {
  late LokalnaBaza baza;
  late TestServerSesija server;
  late LokalneSesije sesije;
  late LokalniIzvorPregleda izvor;

  setUp(() async {
    baza = LokalnaBaza(NativeDatabase.memory());
    server = TestServerSesija();
    sesije = LokalneSesije(server: server, baza: baza);
    final lazniServer = LaznaBaza(kasnjenje: Duration.zero);
    izvor = LokalniIzvorPregleda(
      baza: baza,
      ucitajPregled: UcitajPregled(ponude: lazniServer, prijave: lazniServer, studenti: lazniServer, sat: sat),
      server: lazniServer,
      slanje: TestSlanje(),      
      sat: sat,
    );
  });
  tearDown(() => baza.close());

  Future<int> brojRedova(TableInfo<Table, Object?> tabela) async => (await baza.select(tabela).get()).length;

  group('pokretanje bez mreže', () {
    test('posle prijave aplikacija bez mreže dobija zapamćenog korisnika i njegove podatke', () async {
      await sesije.prijavi(korisnickoIme: 'student1', lozinka: 'x');
      await izvor.osvezi(pocetniKorisnik);

      server.odgovara = false;
      final korisnik = await sesije.trenutni();

      expect(korisnik, pocetniKorisnik);
      expect((await izvor.prati(korisnik).first)!.podaci.mojePrijave, isNotEmpty);
    });

    test('bez mreže i bez zapamćenog korisnika: niko nije prijavljen', () async {
      server.odgovara = false;

      expect(await sesije.trenutni(), isNull);
    });

    test('server kaže da prijava više ne važi: podaci prijave se brišu', () async {
      await sesije.prijavi(korisnickoIme: 'student1', lozinka: 'x');
      await izvor.osvezi(pocetniKorisnik);

      server.prijavljen = null;

      expect(await sesije.trenutni(), isNull);
      expect(await brojRedova(baza.sacuvanePrijave), 0);
      expect(await brojRedova(baza.prijavljeniKorisnik), 0);
    });
  });

  group('odjava, istek i drugi korisnik', () {
    test('odjava briše profil, prijave i zapamćenog korisnika; ponude (javni deo) ostaju', () async {
      await sesije.prijavi(korisnickoIme: 'student1', lozinka: 'x');
      await izvor.osvezi(pocetniKorisnik);

      await sesije.odjavi();

      expect(await brojRedova(baza.podaciStudenta), 0);
      expect(await brojRedova(baza.sacuvanePrijave), 0);
      expect(await brojRedova(baza.prijavljeniKorisnik), 0);
      expect(await brojRedova(baza.javniPodaci), 1);
      expect(await izvor.prati(pocetniKorisnik).first, isNull);
      expect((await izvor.prati(null).first)!.podaci.ponude, isNotEmpty);
    });

    test('odjava bez mreže: greška se javlja, a podaci se ipak brišu', () async {
      await sesije.prijavi(korisnickoIme: 'student1', lozinka: 'x');
      await izvor.osvezi(pocetniKorisnik);
      server.odgovara = false;

      await expectLater(sesije.odjavi(), throwsA(isA<GreskaRepozitorijuma>()));

      expect(await brojRedova(baza.sacuvanePrijave), 0);
      expect(await sesije.trenutni(), isNull);
    });

    test('istek prijave briše podatke prijave pre nego što aplikacija sazna za istek', () async {
      await sesije.prijavi(korisnickoIme: 'student1', lozinka: 'x');
      await izvor.osvezi(pocetniKorisnik);
      final istekla = sesije.istekle.first;

      server.istekni();
      await istekla;

      expect(await brojRedova(baza.sacuvanePrijave), 0);
      expect(await brojRedova(baza.prijavljeniKorisnik), 0);
    });

    test('drugi korisnik se prijavi na istom telefonu: podaci prethodnog se brišu pre upisa novog', () async {
      await sesije.prijavi(korisnickoIme: 'student1', lozinka: 'x');
      await izvor.osvezi(pocetniKorisnik);

      await sesije.prijavi(korisnickoIme: 'student2', lozinka: 'x');

      expect(await brojRedova(baza.sacuvanePrijave), 0);
      expect(await izvor.prati(pocetniKorisnik).first, isNull);
      server.odgovara = false;
      expect(await sesije.trenutni(), marko);
    });

    test('isti korisnik ponovo: podaci ostaju', () async {
      await sesije.prijavi(korisnickoIme: 'student1', lozinka: 'x');
      await izvor.osvezi(pocetniKorisnik);

      await sesije.prijavi(korisnickoIme: 'student1', lozinka: 'x');

      expect(await brojRedova(baza.sacuvanePrijave), greaterThan(0));
    });
  });

  test('nadogradnja baze sa verzije 1: tabela prijavljenog korisnika se doda, podaci ostaju', () async {
    final dir = await Directory.systemTemp.createTemp('erasmusgo');
    addTearDown(() => dir.delete(recursive: true));
    final fajl = File('${dir.path}/erasmusgo.sqlite');
    final stara = BazaVerzije1(NativeDatabase(fajl));
    await stara
        .into(stara.javniPodaci)
        .insert(JavniPodaciCompanion.insert(kljuc: 'javno', ponude: '[]', univerziteti: '[]', osvezeno: sat.sada()));
    await stara.close();

    final nova = LokalnaBaza(NativeDatabase(fajl));
    addTearDown(nova.close);

    expect(await nova.select(nova.javniPodaci).get(), hasLength(1));
    expect(await nova.select(nova.prijavljeniKorisnik).get(), isEmpty);
    expect(await nova.select(nova.redOperacija).get(), isEmpty);
  });
}

class BazaVerzije1 extends LokalnaBaza {
  BazaVerzije1(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createTable(javniPodaci);
      await migrator.createTable(podaciStudenta);
      await migrator.createTable(sacuvanePrijave);
    },
  );
}