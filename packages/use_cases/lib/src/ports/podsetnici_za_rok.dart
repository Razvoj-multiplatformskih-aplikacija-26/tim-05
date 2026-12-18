import 'package:domain/domain.dart';

enum IshodPodsetnika { zakazan, nijePodrzano, dozvolaOdbijena, nepoznato }

abstract interface class PodsetniciZaRok {
  Future<IshodPodsetnika> zakazi(Ponuda ponuda, Univerzitet univerzitet, {required DateTime kada});
}
