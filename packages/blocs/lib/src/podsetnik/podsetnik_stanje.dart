part of 'podsetnik_bloc.dart';

sealed class PodsetnikStanje extends Equatable {
  const PodsetnikStanje();

  @override
  List<Object?> get props => const [];

  @override
  String toString() => '$runtimeType';
}

final class PodsetnikMiruje extends PodsetnikStanje {
  const PodsetnikMiruje();
}

final class PodsetnikZakazuje extends PodsetnikStanje {
  const PodsetnikZakazuje();
}

final class PodsetnikZavrsen extends PodsetnikStanje {
  const PodsetnikZavrsen(this.ishod, {this.kada});

  final IshodPodsetnika ishod;

  final DateTime? kada;

  @override
  List<Object?> get props => [ishod, kada];

  @override
  String toString() => 'PodsetnikZavrsen(${ishod.name})';
}

final class PodsetnikNeuspeo extends PodsetnikStanje {
  const PodsetnikNeuspeo(this.uzrok);

  final Object uzrok;

  @override
  List<Object?> get props => [uzrok];
}
