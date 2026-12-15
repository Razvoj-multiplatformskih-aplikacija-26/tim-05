import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';

import '../pregled_podataka.dart';
import 'slanje_operacija.dart';

abstract interface class IzvorPregleda {

  Stream<SnimakPregleda?> prati(Korisnik? ko);


  Future<void> osvezi(Korisnik? ko);

  Future<void> potvrdiOdbijanje(String kljuc);
}

final class SnimakPregleda extends Equatable {
  const SnimakPregleda(
    this.podaci, {
    required this.osvezeno,
    this.kvarVeze,
    this.cekaSlanje = const {},
    this.odbijene = const [],
  });

  final PregledPodataka podaci;

  final DateTime osvezeno;

  final Object? kvarVeze;

  final Set<IdPrijave> cekaSlanje;

  final List<OdbijenaOperacija> odbijene;

  bool get naMrezi => kvarVeze == null;

  SnimakPregleda copyWith({Object? Function()? kvarVeze}) => SnimakPregleda(
    podaci,
    osvezeno: osvezeno,
    kvarVeze: kvarVeze == null ? this.kvarVeze : kvarVeze(),
    cekaSlanje: cekaSlanje,
    odbijene: odbijene,
  );

  @override
  List<Object?> get props => [podaci, osvezeno, kvarVeze, cekaSlanje, odbijene];
}

final class OdbijenaOperacija extends Equatable {
  const OdbijenaOperacija({required this.kljuc, required this.operacija, required this.razlog});

  final String kljuc;
  final OperacijaPrijave operacija;

  final GreskaDomena? razlog;

  @override
  List<Object?> get props => [kljuc, operacija, razlog];
}
