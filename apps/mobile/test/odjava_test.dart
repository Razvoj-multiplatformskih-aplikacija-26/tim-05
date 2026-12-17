import 'package:blocs/blocs.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/ekrani/profil_ekran.dart';
import 'package:mobile/widgeti/odjava.dart';
import 'package:mobile/widgeti/potrebna_prijava.dart';
import 'package:mobile/zavisnosti.dart';

import 'pomocno.dart';

Future<ZavisnostiAplikacije> otvoriProfil(WidgetTester tester) async {
  postaviTelefon(tester);
  final zavisnosti = ZavisnostiAplikacije.lazne(kasnjenje: Duration.zero);
  await otvoriAplikaciju(tester, zavisnosti);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Profil'));
  await tester.pumpAndSettle();
  return zavisnosti;
}

Future<void> prekiniVezu(WidgetTester tester, ZavisnostiAplikacije zavisnosti) async {
  zavisnosti.laznaBaza!.neuspesniZahtevi = 6;
  tester.element(find.byType(ProfilEkran)).read<ProfilBloc>().add(const ProfilOsvezen());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('odjava bez veze: prvo pitanje šta odjava znači; „Ostani prijavljen" ništa ne menja', (tester) async {
    final zavisnosti = await otvoriProfil(tester);
    await prekiniVezu(tester, zavisnosti);

    await tester.tap(find.byTooltip('Odjavi se'));
    await tester.pumpAndSettle();
    expect(find.text(OdjavaBezVeze.naslov), findsOneWidget);
    expect(find.text(OdjavaBezVeze.tekst), findsOneWidget);

    await tester.tap(find.text(OdjavaBezVeze.ostani));
    await tester.pumpAndSettle();
    expect(find.text(PotrebnaPrijava.poruka), findsNothing);

    await tester.tap(find.byTooltip('Odjavi se'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(OdjavaBezVeze.odjavi));
    await tester.pumpAndSettle();
    expect(find.text(PotrebnaPrijava.poruka), findsOneWidget);
  });

  testWidgets('odjava na mreži: bez pitanja', (tester) async {
    await otvoriProfil(tester);

    await tester.tap(find.byTooltip('Odjavi se'));
    await tester.pumpAndSettle();

    expect(find.text(OdjavaBezVeze.naslov), findsNothing);
    expect(find.text(PotrebnaPrijava.poruka), findsOneWidget);
  });
}