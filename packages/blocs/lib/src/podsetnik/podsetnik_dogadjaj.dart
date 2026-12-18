part of 'podsetnik_bloc.dart';

sealed class PodsetnikDogadjaj {
  const PodsetnikDogadjaj();
}

final class PodsetnikZatrazen extends PodsetnikDogadjaj {
  const PodsetnikZatrazen(this.ponuda, this.univerzitet);

  final Ponuda ponuda;
  final Univerzitet univerzitet;
}
