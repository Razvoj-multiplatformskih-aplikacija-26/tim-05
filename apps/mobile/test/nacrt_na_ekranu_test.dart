import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/ekrani/formular_ekran.dart';
import 'package:mobile/ekrani/moja_prijava_ekran.dart';
import 'package:mobile/ekrani/profil_ekran.dart';
import 'package:mobile/podaci/lazna_baza.dart';
import 'package:mobile/podaci/lazni_podaci.dart';
import 'package:mobile/podaci/lokalno/lokalna_baza.dart';
import 'package:mobile/podaci/lokalno/lokalne_sesije.dart';
import 'package:mobile/podaci/lokalno/lokalni_izvor_pregleda.dart';
import 'package:mobile/zavisnosti.dart';
import 'package:use_cases/use_cases.dart';

import 'lokalne_sesije_test.dart' show TestServerSesija;
import 'pomocno.dart' show otvoriAplikaciju;
import 'test_slanje.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<void> sacekaj(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
  }

  testWidgets('izmena nacrta bez veze: formular se zatvori jednom, detalj pokaže „U pripremi · čeka slanje"', (
    tester,
  ) async {
    final sat = FiksniSat(DateTime(2026, 12, 15, 11));
    final baza = LokalnaBaza(NativeDatabase.memory());
    final naServeru = LaznaBaza(kasnjenje: Duration.zero);
    final izvor = LokalniIzvorPregleda(
      baza: baza,
      ucitajPregled: UcitajPregled(ponude: naServeru, prijave: naServeru, studenti: naServeru, sat: sat),
      server: naServeru,
      slanje: TestSlanje(),
      sat: sat,
    );
    final sesije = LokalneSesije(server: TestServerSesija(), baza: baza);
    await tester.runAsync(() async {
      await sesije.prijavi(korisnickoIme: 'student1', lozinka: 'x');
      await izvor.osvezi(pocetniKorisnik);
    });
    naServeru.neuspesniZahtevi = 1000000;

    tester.view.physicalSize = const Size(1600, 2600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await otvoriAplikaciju(
      tester,
      ZavisnostiAplikacije(
        sat: sat,
        ponude: naServeru,
        prijave: izvor,
        studenti: naServeru,
        sesije: sesije,
        izvor: izvor,
      ),
    );
    await sacekaj(tester);

    await tester.tap(find.text('Profil'));
    await sacekaj(tester);
    await tester.tap(find.descendant(of: find.byType(ProfilEkran), matching: find.text('Lisabon')));
    await sacekaj(tester);
    await tester.tap(find.text('Izmeni i pošalji'));
    await sacekaj(tester);

    await tester.enterText(
      find.byKey(FormularEkran.kljucPisma),
      'Lisabon me zanima zbog programa informatike, mora i istraživanja.',
    );
    await tester.tap(find.text('Sačuvaj'));
    await sacekaj(tester);

    expect(find.text('Izmene su sačuvane.'), findsOneWidget);
    expect(find.byType(FormularEkran), findsNothing);
    expect(find.byType(MojaPrijavaEkran), findsOneWidget);
    expect(
      find.descendant(of: find.byType(MojaPrijavaEkran), matching: find.text('U pripremi · čeka slanje')),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}