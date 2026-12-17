import 'dart:io';

import 'package:domain/domain.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/podaci/lazna_baza.dart';
import 'package:mobile/podaci/lazni_podaci.dart';
import 'package:mobile/podaci/lokalno/lokalna_baza.dart';
import 'package:mobile/podaci/lokalno/lokalni_izvor_pregleda.dart';
import 'package:use_cases/use_cases.dart';

import 'test_slanje.dart';

final sat = FiksniSat(DateTime(2026, 12, 12, 9, 30));

final andrejeve = [
  for (final p in pocetnePrijave)
    if (p.idStudenta == pocetniKorisnik.id) p,
];

LokalniIzvorPregleda izvorNad(LokalnaBaza baza, LaznaBaza server, {SlanjeOperacija? slanje}) => LokalniIzvorPregleda(
  baza: baza,
  ucitajPregled: UcitajPregled(ponude: server, prijave: server, studenti: server, sat: sat),
  server: server,
  slanje: slanje ?? TestSlanje(),
  sat: sat,
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late LokalnaBaza baza;
  late LaznaBaza server;

  setUp(() {
    baza = LokalnaBaza(NativeDatabase.memory());
    server = LaznaBaza(kasnjenje: Duration.zero);
  });
  tearDown(() => baza.close());

  test('pre prvog osvezavanja baza je prazna: tok nema snimak', () async {
    expect(await izvorNad(baza, server).prati(pocetniKorisnik).first, isNull);
  });

  test('odgovor servera se upisuje u bazu, a ekran ga dobija iz baze kroz tok', () async {
    final izvor = izvorNad(baza, server);

    await izvor.osvezi(pocetniKorisnik);

    expect(await baza.select(baza.sacuvanePrijave).get(), isNotEmpty);
    final snimak = (await izvor.prati(pocetniKorisnik).first)!;
    expect(snimak.podaci.student, pocetniStudent);
    expect(snimak.podaci.mojePrijave.length, andrejeve.length);
    expect(snimak.podaci.ponude.length, pocetnePonude.length);
    expect(snimak.podaci.sacuvane, pocetneSacuvane);
    expect(snimak.osvezeno, sat.sada());
    expect(snimak.naMrezi, isTrue);
  });

  test('promena u bazi stize na ekran sama, bez novog citanja', () async {
    final izvor = izvorNad(baza, server);
    await izvor.osvezi(pocetniKorisnik);
    final snimci = izvor.prati(pocetniKorisnik).map((s) => s?.podaci.mojePrijave.length);

    final dve = expectLater(snimci, emitsInOrder([andrejeve.length, andrejeve.length - 1]));
    await (baza.delete(baza.sacuvanePrijave)..where((p) => p.id.equals(andrejeve.first.id.vrednost))).go();
    await dve;
  });

  test('osvezavanje bez veze: greska, a poslednji podaci ostaju uz razlog; uspesno osvezavanje brise razlog', () async {
    final izvor = izvorNad(baza, server);
    await izvor.osvezi(pocetniKorisnik);

    server.neuspesniZahtevi = 6;
    await expectLater(izvor.osvezi(pocetniKorisnik), throwsA(isA<GreskaRepozitorijuma>()));

    final vanMreze = (await izvor.prati(pocetniKorisnik).first)!;
    expect(vanMreze.naMrezi, isFalse);
    expect(vanMreze.kvarVeze, isA<GreskaRepozitorijuma>());
    expect(vanMreze.podaci.mojePrijave.length, andrejeve.length);
    expect(vanMreze.osvezeno, sat.sada());

    await izvor.osvezi(pocetniKorisnik);
    expect((await izvor.prati(pocetniKorisnik).first)!.naMrezi, isTrue);
  });

  test('ponovno pokretanje bez mreze: podaci iz baze odmah, bez ijednog poziva serveru', () async {
    final dir = await Directory.systemTemp.createTemp('erasmusgo');
    addTearDown(() => dir.delete(recursive: true));
    final fajl = File('${dir.path}/erasmusgo.sqlite');
    final prva = LokalnaBaza(NativeDatabase(fajl));
    await izvorNad(prva, server).osvezi(pocetniKorisnik);
    await prva.close();

    final bezMreze = LaznaBaza(kasnjenje: Duration.zero)..neuspesniZahtevi = 1000;
    final druga = LokalnaBaza(NativeDatabase(fajl));
    addTearDown(druga.close);
    final snimak = (await izvorNad(druga, bezMreze).prati(pocetniKorisnik).first)!;

    expect(snimak.podaci.mojePrijave.length, andrejeve.length);
    expect(bezMreze.neuspesniZahtevi, 1000);
  });

  test('prijava koje vise nema na serveru nestaje i iz baze', () async {
    final izvor = izvorNad(baza, server);
    await izvor.osvezi(pocetniKorisnik);
    final obrisana = andrejeve.firstWhere((p) => p.stanje.mozeSeObrisati);

    await server.obrisi(obrisana.id);
    await izvor.osvezi(pocetniKorisnik);

    final snimak = (await izvor.prati(pocetniKorisnik).first)!;
    expect(snimak.podaci.prijava(obrisana.id), isNull);
  });

  test('gost vidi samo javni deo; za studenta snimak postoji tek kada su u bazi i njegovi podaci', () async {
    final izvor = izvorNad(baza, server);
    await izvor.osvezi(null);

    final gost = (await izvor.prati(null).first)!;
    expect(gost.podaci.student, isNull);
    expect(gost.podaci.ponude, isNotEmpty);
    expect(await izvor.prati(pocetniKorisnik).first, isNull);
  });

  test('dva istovremena osvezavanja istog korisnika su jedno', () {
    final izvor = izvorNad(baza, server);

    final prvo = izvor.osvezi(pocetniKorisnik);
    expect(identical(prvo, izvor.osvezi(pocetniKorisnik)), isTrue);
    return prvo;
  });

  test('stanje prijave iz baze je isto kao sa servera (preslikavanje kroz ugovor)', () async {
    final izvor = izvorNad(baza, server);
    await izvor.osvezi(pocetniKorisnik);

    final snimak = (await izvor.prati(pocetniKorisnik).first)!;
    for (final prijava in andrejeve) {
      expect(snimak.podaci.prijava(prijava.id)?.stanje.runtimeType, prijava.stanje.runtimeType);
    }
    expect(snimak.podaci.prijava(andrejeve.first.id), isA<Prijava>());
  });
}
