import 'package:domain/domain.dart';
import 'package:podsetnik_za_rok/podsetnik_za_rok.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

final class PodsetniciUredjaja implements PodsetniciZaRok {
  PodsetniciUredjaja({this.zakazivac});

  final ZakazivacPodsetnika? zakazivac;

  @override
  Future<IshodPodsetnika> zakazi(Ponuda ponuda, Univerzitet univerzitet, {required DateTime kada}) async {
    final podsetnik = Podsetnik(
      id: 'rok-${ponuda.id.vrednost}',
      naslov: 'Rok za prijavu: ${univerzitet.grad}',
      tekst:
          'Prijave za ${univerzitet.naziv} (${nazivSemestra(ponuda.semestar).toLowerCase()}) '
          'primaju se do ${formatKratakDatum(ponuda.rok.toLocal())} u ${formatVreme(ponuda.rok)}.',
      kada: kada,
    );
    return switch (await (zakazivac ?? PodsetnikPlatforma.instance).zakazi(podsetnik)) {
      IshodZakazivanja.zakazan => IshodPodsetnika.zakazan,
      IshodZakazivanja.nijePodrzano => IshodPodsetnika.nijePodrzano,
      IshodZakazivanja.dozvolaOdbijena => IshodPodsetnika.dozvolaOdbijena,
      IshodZakazivanja.nepoznato => IshodPodsetnika.nepoznato,
    };
  }
}
