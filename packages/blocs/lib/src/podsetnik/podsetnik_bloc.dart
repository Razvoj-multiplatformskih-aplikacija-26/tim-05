import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';
import 'package:use_cases/use_cases.dart';

part 'podsetnik_dogadjaj.dart';
part 'podsetnik_stanje.dart';

final class PodsetnikBloc extends Bloc<PodsetnikDogadjaj, PodsetnikStanje> {
  PodsetnikBloc({required this.zakaziPodsetnik}) : super(const PodsetnikMiruje()) {
    on<PodsetnikZatrazen>(_zakazi);
  }

  final ZakaziPodsetnik zakaziPodsetnik;

  bool nudiZa(Ponuda ponuda) => zakaziPodsetnik.nudiZa(ponuda);

  Future<void> _zakazi(PodsetnikZatrazen dogadjaj, Emitter<PodsetnikStanje> emit) async {
    if (state is PodsetnikZakazuje) return;
    emit(const PodsetnikZakazuje());
    final kada = zakaziPodsetnik.kadaZa(dogadjaj.ponuda);
    try {
      final ishod = await zakaziPodsetnik(dogadjaj.ponuda, dogadjaj.univerzitet);
      emit(PodsetnikZavrsen(ishod, kada: kada));
    } on Exception catch (uzrok) {
      emit(PodsetnikNeuspeo(uzrok));
    }
  }
}
