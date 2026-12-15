import 'package:blocs/blocs.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/ekrani/pocetna_ekran.dart';
import 'package:mobile/widgeti/kartica_ponude.dart';
import 'package:mobile/zavisnosti.dart';
import 'package:use_cases/use_cases.dart';

import 'pomocno.dart';

void main() {
  testWidgets('stanje veze i vreme osvezavanja: na mrezi, pa bez veze sa poslednjim podacima, pa ponovo', (
    tester,
  ) async {
    postaviTelefon(tester);
    final zavisnosti = ZavisnostiAplikacije.lazne(
      sat: FiksniSat(DateTime(2026, 12, 12, 9, 30)),
      kasnjenje: Duration.zero,
    );
    await otvoriAplikaciju(tester, zavisnosti);
    await tester.pumpAndSettle();
    expect(find.text('Na mreži · osveženo 09:30'), findsOneWidget);

    zavisnosti.laznaBaza!.neuspesniZahtevi = 6;
    tester.element(find.byType(PocetnaEkran)).read<PonudeBloc>().add(const PonudeOsvezene());
    await tester.pumpAndSettle();

    expect(find.textContaining('Prikazani su podaci od 09:30.'), findsOneWidget);
    expect(find.byType(KarticaPonude), findsWidgets);

    zavisnosti.laznaBaza!.neuspesniZahtevi = 6;
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Prikazani su podaci od 09:30.'), findsOneWidget);

    await tester.tap(find.text('Pokušaj ponovo'));
    await tester.pumpAndSettle();
    expect(find.text('Na mreži · osveženo 09:30'), findsOneWidget);
  });
}
