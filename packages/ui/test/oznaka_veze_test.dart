import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

void main() {
  final vreme = DateTime(2026, 12, 12, 9, 5);

  Widget okvir(Widget dete) => MaterialApp(home: Scaffold(body: dete));

  testWidgets('na mreži: kaže vreme poslednjeg osvežavanja i ne nudi ponovni pokušaj', (tester) async {
    await tester.pumpWidget(okvir(OznakaVeze(kvar: null, poslednjaVeza: vreme, onPonovo: () {})));

    expect(find.text('Na mreži · osveženo 09:05'), findsOneWidget);
    expect(find.text('Pokušaj ponovo'), findsNothing);
  });

  testWidgets('bez veze: razlog bez tehničkog teksta, od kada su podaci i ponovni pokušaj', (tester) async {
    var pokusaji = 0;
    await tester.pumpWidget(
      okvir(
        OznakaVeze(
          kvar: const GreskaRepozitorijuma('ClientException: Connection refused', vrsta: VrstaKvara.nemaVeze),
          poslednjaVeza: vreme,
          onPonovo: () => pokusaji++,
        ),
      ),
    );

    expect(find.text('Nema veze sa serverom. Prikazani su podaci od 09:05.'), findsOneWidget);
    expect(find.textContaining('Connection refused'), findsNothing);
    await tester.tap(find.text('Pokušaj ponovo'));
    expect(pokusaji, 1);
  });

  testWidgets('server je odgovorio greškom: druga poruka nego kada veze nema', (tester) async {
    await tester.pumpWidget(
      okvir(
        OznakaVeze(
          kvar: const GreskaRepozitorijuma('500', vrsta: VrstaKvara.greskaServera),
          poslednjaVeza: vreme,
        ),
      ),
    );

    expect(find.text('Greška na serveru. Prikazani su podaci od 09:05.'), findsOneWidget);
  });
}