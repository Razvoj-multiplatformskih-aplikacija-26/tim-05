import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

final class ZabelezeniPodsetnici implements PodsetniciZaRok {
  ZabelezeniPodsetnici([this.ishod = IshodPodsetnika.zakazan]);

  final IshodPodsetnika ishod;
  final zahtevi = <(IdPonude, DateTime)>[];

  @override
  Future<IshodPodsetnika> zakazi(Ponuda ponuda, Univerzitet univerzitet, {required DateTime kada}) async {
    zahtevi.add((ponuda.id, kada));
    return ishod;
  }
}

final sada = DateTime(2026, 12, 15, 11);

Ponuda ponuda(DateTime rok) => Ponuda(
  id: const IdPonude('po-8'),
  idUniverziteta: const IdUniverziteta('u-uu'),
  oblast: 'Računarstvo',
  semestar: const Semestar(vrsta: VrstaSemestra.zimski, akademskaGodina: '2027/28'),
  brojMesta: 2,
  rok: rok,
  minimalniProsek: 8.0,
  zahtevJezika: const ZahtevJezika(jezik: Jezik.engleski, nivo: NivoJezika.b2),
  opis: 'Opis.',
  objavio: const IdKorisnika('k-uu'),
  objavljena: DateTime(2026, 10, 1),
);

const upsala = Univerzitet(
  id: IdUniverziteta('u-uu'),
  naziv: 'Uppsala universitet',
  grad: 'Upsala',
  drzava: 'Švedska',
  oznakaDrzave: 'SE',
);

void main() {
  ZakaziPodsetnik zakazi(ZabelezeniPodsetnici port, {Duration? zaProbu}) =>
      ZakaziPodsetnik(podsetnici: port, sat: FiksniSat(sada), zaProbu: zaProbu);

  test('podsetnik stize dan pre roka', () async {
    final port = ZabelezeniPodsetnici();
    final rok = DateTime(2027, 3, 17, 23, 59);

    expect(await zakazi(port)(ponuda(rok), upsala), IshodPodsetnika.zakazan);
    expect(port.zahtevi.single, (const IdPonude('po-8'), DateTime(2027, 3, 16, 23, 59)));
  });

  test('rok za manje od dana: podsetnik odmah', () async {
    final port = ZabelezeniPodsetnici();

    await zakazi(port)(ponuda(sada.add(const Duration(hours: 5))), upsala);

    expect(port.zahtevi.single.$2, sada);
  });

  test('rok je prosao: podsetnik se ne nudi, port se ne zove', () async {
    final port = ZabelezeniPodsetnici();
    final prosao = ponuda(sada.subtract(const Duration(minutes: 1)));

    expect(zakazi(port).nudiZa(prosao), isFalse);
    expect(await zakazi(port)(prosao, upsala), IshodPodsetnika.nijePodrzano);
    expect(port.zahtevi, isEmpty);
  });

  test('ishod uredjaja (dozvola odbijena, nepoznato) prolazi do aplikacije nepromenjen', () async {
    final rok = DateTime(2027, 3, 17, 23, 59);
    for (final ishod in [IshodPodsetnika.dozvolaOdbijena, IshodPodsetnika.nijePodrzano, IshodPodsetnika.nepoznato]) {
      expect(await zakazi(ZabelezeniPodsetnici(ishod))(ponuda(rok), upsala), ishod);
    }
  });

  test('demonstracija (zaProbu): podsetnik posle zadatog vremena, i kada je rok daleko', () async {
    final port = ZabelezeniPodsetnici();

    await zakazi(port, zaProbu: Duration.zero)(ponuda(DateTime(2027, 3, 17, 23, 59)), upsala);

    expect(port.zahtevi.single.$2, sada);
  });
}
