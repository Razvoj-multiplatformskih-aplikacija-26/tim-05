import 'podsetnik_api.g.dart';

enum IshodZakazivanja { zakazan, nijePodrzano, dozvolaOdbijena, nepoznato }

final class Podsetnik {
  const Podsetnik({required this.id, required this.naslov, required this.tekst, required this.kada});

  final String id;
  final String naslov;
  final String tekst;
  final DateTime kada;
}

abstract interface class ZakazivacPodsetnika {
  Future<IshodZakazivanja> zakazi(Podsetnik podsetnik);
}

abstract final class PodsetnikPlatforma {
  static ZakazivacPodsetnika instance = KanalZakazivac();
}

final class KanalZakazivac implements ZakazivacPodsetnika {
  KanalZakazivac({PodsetnikApi? api}) : _api = api ?? PodsetnikApi();

  final PodsetnikApi _api;

  @override
  Future<IshodZakazivanja> zakazi(Podsetnik podsetnik) async {
    final poruka = PorukaPodsetnika(
      id: podsetnik.id,
      naslov: podsetnik.naslov,
      tekst: podsetnik.tekst,
      kadaMs: podsetnik.kada.millisecondsSinceEpoch,
    );
    return switch (await _api.zakazi(poruka)) {
      OdgovorPlatforme.zakazan => IshodZakazivanja.zakazan,
      OdgovorPlatforme.nijePodrzano => IshodZakazivanja.nijePodrzano,
      OdgovorPlatforme.dozvolaOdbijena => IshodZakazivanja.dozvolaOdbijena,
    };
  }
}

final class NepoznatZakazivac implements ZakazivacPodsetnika {
  static void registerWith() => PodsetnikPlatforma.instance = NepoznatZakazivac();

  @override
  Future<IshodZakazivanja> zakazi(Podsetnik podsetnik) async => IshodZakazivanja.nepoznato;
}
