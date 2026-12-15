import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';

sealed class OperacijaPrijave extends Equatable {
  const OperacijaPrijave(this.idPrijave);

  final IdPrijave idPrijave;
}

final class PovlacenjePrijave extends OperacijaPrijave {
  const PovlacenjePrijave(super.idPrijave);

  @override
  List<Object?> get props => [idPrijave];
}

final class NoviNacrt extends OperacijaPrijave {
  const NoviNacrt(super.idPrijave, {required this.idPonude, required this.pismo, this.napomena});

  final IdPonude idPonude;
  final MotivacionoPismo pismo;
  final String? napomena;

  @override
  List<Object?> get props => [idPrijave, idPonude, pismo.tekst, napomena];
}

final class IzmenaNacrta extends OperacijaPrijave {
  const IzmenaNacrta(super.idPrijave, {required this.pismo, this.napomena});

  final MotivacionoPismo pismo;
  final String? napomena;

  @override
  List<Object?> get props => [idPrijave, pismo.tekst, napomena];
}


abstract interface class SlanjeOperacija {
  Future<Rezultat<Prijava>> posalji(OperacijaPrijave operacija, {required String kljuc});
}
