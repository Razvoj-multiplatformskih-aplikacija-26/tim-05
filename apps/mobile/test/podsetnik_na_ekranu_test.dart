import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/ekrani/ponuda_ekran.dart';
import 'package:mobile/zavisnosti.dart';
import 'package:use_cases/use_cases.dart';

import 'pomocno.dart';

final class TestUredjaj implements PodsetniciZaRok {
  TestUredjaj(this.ishod);

  IshodPodsetnika ishod;
  final zahtevi = <(IdPonude, DateTime)>[];

  @override
  Future<IshodPodsetnika> zakazi(Ponuda ponuda, Univerzitet univerzitet, {required DateTime kada}) async {
    zahtevi.add((ponuda.id, kada));
    return ishod;
  }
}

void main() {
  Future<void> otvoriUpsalu(WidgetTester tester, TestUredjaj? uredjaj) async {
    tester.view.physicalSize = const Size(1600, 2800);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await otvoriAplikaciju(tester, ZavisnostiAplikacije.lazne(kasnjenje: Duration.zero, podsetnici: uredjaj));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Upsala'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Upsala'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Podseti me dan pre roka'),
      300,
      scrollable: find.descendant(of: find.byType(PonudaEkran), matching: find.byType(Scrollable)).first,
    );
  }

  testWidgets('zakazan: poruka sa vremenom, a uredjaj dobija bas tu ponudu', (tester) async {
    final uredjaj = TestUredjaj(IshodPodsetnika.zakazan);
    await otvoriUpsalu(tester, uredjaj);

    await tester.tap(find.text('Podseti me dan pre roka'));
    await tester.pumpAndSettle();

    expect(uredjaj.zahtevi.single.$1, const IdPonude('po-8'));
    expect(find.textContaining('Podsetnik je zakazan za '), findsOneWidget);
  });

  testWidgets('dozvola odbijena: ekran kaze sta da korisnik uradi', (tester) async {
    await otvoriUpsalu(tester, TestUredjaj(IshodPodsetnika.dozvolaOdbijena));

    await tester.tap(find.text('Podseti me dan pre roka'));
    await tester.pumpAndSettle();

    expect(
      find.text('Podsetnik nije zakazan: obaveštenja nisu dozvoljena. Dozvolite ih u podešavanjima telefona.'),
      findsOneWidget,
    );
  });

  testWidgets('platforma bez implementacije: „Podsetnik nije dostupan na ovom uređaju."', (tester) async {
    await otvoriUpsalu(tester, TestUredjaj(IshodPodsetnika.nepoznato));

    await tester.tap(find.text('Podseti me dan pre roka'));
    await tester.pumpAndSettle();

    expect(find.text('Podsetnik nije dostupan na ovom uređaju.'), findsOneWidget);
  });

  testWidgets('pravi plugin, kanal bez prijemnika (test na racunaru): „Pokušajte ponovo", bez pada', (tester) async {
    await otvoriUpsalu(tester, null);

    await tester.tap(find.text('Podseti me dan pre roka'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();

    expect(find.text('Podsetnik nije zakazan. Pokušajte ponovo.'), findsOneWidget);
  });
}


 
