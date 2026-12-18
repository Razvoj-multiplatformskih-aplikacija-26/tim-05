import 'package:domain/domain.dart';

import 'ports/podsetnici_za_rok.dart';
import 'sat.dart';


final class ZakaziPodsetnik {
  const ZakaziPodsetnik({required this.podsetnici, required this.sat, this.zaProbu});

  static const unapred = Duration(days: 1);

  final PodsetniciZaRok podsetnici;
  final Sat sat;

  final Duration? zaProbu;

  DateTime? kadaZa(Ponuda ponuda) {
    final sada = sat.sada();
    if (!ponuda.rok.isAfter(sada)) return null;
    if (zaProbu case final proba?) return sada.add(proba);
    final danPre = ponuda.rok.subtract(unapred);
    return danPre.isAfter(sada) ? danPre : sada;
  }

  bool nudiZa(Ponuda ponuda) => kadaZa(ponuda) != null;

  Future<IshodPodsetnika> call(Ponuda ponuda, Univerzitet univerzitet) async {
    final kada = kadaZa(ponuda);
    if (kada == null) return IshodPodsetnika.nijePodrzano;
    return podsetnici.zakazi(ponuda, univerzitet, kada: kada);
  }
}
