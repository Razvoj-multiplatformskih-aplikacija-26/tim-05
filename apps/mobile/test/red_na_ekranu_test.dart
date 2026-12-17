import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/ekrani/profil_ekran.dart';
import 'package:mobile/podaci/lazna_baza.dart';
import 'package:mobile/podaci/lazne_sesije.dart';
import 'package:mobile/podaci/lazni_podaci.dart';
import 'package:mobile/widgeti/odjava.dart';
import 'package:mobile/zavisnosti.dart';
import 'package:use_cases/use_cases.dart';

import 'pomocno.dart';

const tuWien = IdPrijave('p-2');

final class RucniIzvor implements IzvorPregleda {
  final _tok = StreamController<SnimakPregleda?>.broadcast();
  SnimakPregleda? snimak;
  final potvrdjena = <String>[];

  void objavi(SnimakPregleda novi) {
    snimak = novi;
    _tok.add(novi);
  }

  @override
  Stream<SnimakPregleda?> prati(Korisnik? ko) => Stream.multi((s) {
    s.add(ko == null ? null : snimak);
    final p = _tok.stream.listen((n) => s.add(ko == null ? null : n));
    s.onCancel = p.cancel;
  });

  @override
  Future<void> osvezi(Korisnik? ko) async {}

  @override
  Future<void> potvrdiOdbijanje(String kljuc) async => potvrdjena.add(kljuc);
}

void main() {
  late RucniIzvor izvor;
  late PregledPodataka podaci;

  Future<void> otvori(WidgetTester tester) async {
    final baza = LaznaBaza(kasnjenje: Duration.zero);
    final sat = FiksniSat(DateTime(2026, 12, 15, 11));
    final prijava = (await tester.runAsync(() => baza.prijava(tuWien)))!;
    await tester.runAsync(
      () => baza.sacuvaj(
        prijava.copyWith(stanje: Povucena(kada: sat.sada())),
        iz: prijava.stanje,
      ),
    );
    podaci = (await tester.runAsync(
      () => UcitajPregled(ponude: baza, prijave: baza, studenti: baza, sat: sat)(pocetniKorisnik),
    ))!;
    izvor = RucniIzvor()..snimak = SnimakPregleda(podaci, osvezeno: sat.sada());
    postaviTelefon(tester);
    await otvoriAplikaciju(
      tester,
      ZavisnostiAplikacije(
        sat: sat,
        ponude: baza,
        prijave: baza,
        studenti: baza,
        sesije: LazneSesije(prijavljen: pocetniKorisnik),
        izvor: izvor,
      ),
    );
    await tester.pumpAndSettle();
  }

  SnimakPregleda saRedom({Set<IdPrijave> cekaSlanje = const {}, List<OdbijenaOperacija> odbijene = const []}) =>
      SnimakPregleda(podaci, osvezeno: DateTime(2026, 12, 15, 11), cekaSlanje: cekaSlanje, odbijene: odbijene);

  testWidgets('povučena prijava koja čeka slanje: oznaka na Profilu; odjava kaže broj neposlatih izmena', (
    tester,
  ) async {
    await otvori(tester);
    izvor.objavi(saRedom(cekaSlanje: {tuWien}));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Povučena · čeka slanje'),
      300,
      scrollable: find.descendant(of: find.byType(ProfilEkran), matching: find.byType(Scrollable)).first,
    );
    expect(find.text('Povučena · čeka slanje'), findsOneWidget);
    await tester.drag(
      find.descendant(of: find.byType(ProfilEkran), matching: find.byType(Scrollable)).first,
      const Offset(0, 3000),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Odjavi se'));
    await tester.pumpAndSettle();
    expect(find.text(OdjavaBezVeze.naslovNeposlate), findsOneWidget);
    expect(find.textContaining('Neposlate izmene: 1.'), findsOneWidget);
    expect(find.textContaining('kao ${pocetniKorisnik.korisnickoIme}'), findsOneWidget);
    await tester.tap(find.text(OdjavaBezVeze.ostani));
    await tester.pumpAndSettle();
  });

  testWidgets('odbijena operacija: poruka sa razlogom na Početnoj i na Profilu, dok se ne pritisne „U redu"', (
    tester,
  ) async {
    await otvori(tester);
    final odbijena = OdbijenaOperacija(
      kljuc: 'kljuc-1',
      operacija: const PovlacenjePrijave(tuWien),
      razlog: NedozvoljenPrelaz(
        iz: Odbijena(odlucio: const IdKorisnika('k-1'), kada: DateTime(2026, 12, 15), razlog: 'Popunjena mesta.'),
        u: Povucena(kada: DateTime(2026, 12, 15)),
      ),
    );
    izvor.objavi(saRedom(odbijene: [odbijena]));
    await tester.pumpAndSettle();

    const poruka =
        'Povlačenje prijave (Beč) nije prihvaćeno. '
        'Promena nije moguća: prijava je u međuvremenu odbijena. Razlog: Popunjena mesta.';
    expect(find.text(poruka), findsOneWidget);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text(poruka), findsOneWidget);

    await tester.tap(find.text('U redu'));
    await tester.pumpAndSettle();
    expect(izvor.potvrdjena, ['kljuc-1']);

    izvor.objavi(saRedom());
    await tester.pumpAndSettle();
    expect(find.text(poruka), findsNothing);
  });
}