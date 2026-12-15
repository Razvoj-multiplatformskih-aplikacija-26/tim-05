import 'package:domain/domain.dart';

import 'ports/izvor_pregleda.dart';

final class PratiPregled {
  const PratiPregled({required this.izvor});

  final IzvorPregleda izvor;

  Stream<SnimakPregleda?> call(Korisnik? ko) => izvor.prati(ko);
}

final class OsveziPregled {
  const OsveziPregled({required this.izvor});

  final IzvorPregleda izvor;

  Future<void> call(Korisnik? ko) => izvor.osvezi(ko);
}

final class PotvrdiOdbijanje {
  const PotvrdiOdbijanje({required this.izvor});

  final IzvorPregleda izvor;

  Future<void> call(String kljuc) => izvor.potvrdiOdbijanje(kljuc);
}
