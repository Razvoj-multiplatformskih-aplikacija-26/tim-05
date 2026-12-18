import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

import 'pomocno.dart';

final class TestUredjaj implements PodsetniciZaRok {
  TestUredjaj({this.ishod = IshodPodsetnika.zakazan, this.kvar});

  final IshodPodsetnika ishod;
  final Exception? kvar;
  var pozivi = 0;

  Completer<void>? cekaj;

  @override
  Future<IshodPodsetnika> zakazi(Ponuda ponuda, Univerzitet univerzitet, {required DateTime kada}) async {
    pozivi++;
    await cekaj?.future;
    if (kvar case final kvar?) throw kvar;
    return ishod;
  }
}

const milano = Univerzitet(
  id: IdUniverziteta('u-polimi'),
  naziv: 'Politecnico di Milano',
  grad: 'Milano',
  drzava: 'Italija',
  oznakaDrzave: 'IT',
);

PodsetnikBloc napravi(TestUredjaj uredjaj) => PodsetnikBloc(
  zakaziPodsetnik: ZakaziPodsetnik(podsetnici: uredjaj, sat: sat),
);

void main() {
  final rok = ponuda().rok;

  blocTest<PodsetnikBloc, PodsetnikStanje>(
    'zakazan: zakazuje, pa zavrsen sa vremenom dan pre roka',
    build: () => napravi(TestUredjaj()),
    act: (bloc) => bloc.add(PodsetnikZatrazen(ponuda(), milano)),
    expect: () => [
      const PodsetnikZakazuje(),
      PodsetnikZavrsen(IshodPodsetnika.zakazan, kada: rok.subtract(const Duration(days: 1))),
    ],
  );

  blocTest<PodsetnikBloc, PodsetnikStanje>(
    'dozvola odbijena stize do ekrana kao ishod',
    build: () => napravi(TestUredjaj(ishod: IshodPodsetnika.dozvolaOdbijena)),
    act: (bloc) => bloc.add(PodsetnikZatrazen(ponuda(), milano)),
    expect: () => [
      const PodsetnikZakazuje(),
      PodsetnikZavrsen(IshodPodsetnika.dozvolaOdbijena, kada: rok.subtract(const Duration(days: 1))),
    ],
  );

  final kvar = Exception('channel-error');
  blocTest<PodsetnikBloc, PodsetnikStanje>(
    'izuzetak sa kanala: neuspeo, bez pada aplikacije',
    build: () => napravi(TestUredjaj(kvar: kvar)),
    act: (bloc) => bloc.add(PodsetnikZatrazen(ponuda(), milano)),
    expect: () => [const PodsetnikZakazuje(), PodsetnikNeuspeo(kvar)],
  );

  test('drugi dodir dok traje (npr. otvoreno pitanje za dozvolu) ne salje nista', () async {
    final uredjaj = TestUredjaj()..cekaj = Completer<void>();
    final bloc = napravi(uredjaj)..add(PodsetnikZatrazen(ponuda(), milano));
    await Future<void>.delayed(Duration.zero);
    bloc.add(PodsetnikZatrazen(ponuda(), milano));
    await Future<void>.delayed(Duration.zero);
    uredjaj.cekaj!.complete();
    await Future<void>.delayed(Duration.zero);
    await bloc.close();

    expect(uredjaj.pozivi, 1);
  });

  test('nudiZa: samo dok rok nije prosao', () {
    final bloc = napravi(TestUredjaj());
    addTearDown(bloc.close);

    expect(bloc.nudiZa(ponuda()), isTrue);
  });
}
