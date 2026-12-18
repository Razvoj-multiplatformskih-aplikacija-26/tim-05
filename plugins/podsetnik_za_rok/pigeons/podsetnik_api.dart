import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/podsetnik_api.g.dart',
    kotlinOut: 'android/src/main/kotlin/rs/raf/erasmus/podsetnik_za_rok/PodsetnikApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'rs.raf.erasmus.podsetnik_za_rok'),
  ),
)
class PorukaPodsetnika {
  PorukaPodsetnika({required this.id, required this.naslov, required this.tekst, required this.kadaMs});

  String id;
  String naslov;
  String tekst;

  int kadaMs;
}

enum OdgovorPlatforme { zakazan, nijePodrzano, dozvolaOdbijena }

@HostApi()
abstract class PodsetnikApi {
  @async
  OdgovorPlatforme zakazi(PorukaPodsetnika poruka);
}
