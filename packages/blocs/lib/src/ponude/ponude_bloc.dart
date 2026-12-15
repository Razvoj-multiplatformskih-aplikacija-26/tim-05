import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';
import 'package:use_cases/use_cases.dart';

part 'ponude_dogadjaj.dart';
part 'ponude_stanje.dart';

final class PonudeBloc extends Bloc<PonudeDogadjaj, PonudeStanje> {
  PonudeBloc({
    required this.pratiPregled,
    required this.osveziPregled,
    required this.promeniSacuvanu,
    this.osveziNa,
    this._korisnik,
  }) : super(const PonudeUcitavanje()) {
    on<PonudeZatrazene>((dogadjaj, emit) => _pratiIspocetka(emit, zapamceni: _trenutniFilteri()));
    on<PonudeKorisnikPromenjen>((dogadjaj, emit) {
      _korisnik = dogadjaj.korisnik;
      return _pratiIspocetka(emit, zapamceni: _trenutniFilteri());
    });
    on<_SnimakPonudaStigao>(_onSnimak);
    on<PonudeOsvezene>((dogadjaj, emit) async {
      try {
        await _osvezi(emit);
      } finally {
        dogadjaj.gotovo?.complete();
      }
    });
    on<_TajmerPonuda>((dogadjaj, emit) => _pretplata == null ? null : _osvezi(emit));
    on<FilteriPromenjeni>((dogadjaj, emit) {
      final trenutno = state;
      if (trenutno is PonudeUcitane) emit(trenutno.copyWith(filteri: dogadjaj.filteri));
    });
    on<SacuvanaPromenjena>(_onSacuvanaPromenjena);
    on<ObavestenjePonudaProcitano>((dogadjaj, emit) {
      final trenutno = state;
      if (trenutno is PonudeUcitane && trenutno.obavestenje != null) emit(trenutno.copyWith(obavestenje: () => null));
    });

    if (osveziNa case final period?) _tajmer = Timer.periodic(period, (_) => add(const _TajmerPonuda()));
  }

  final PratiPregled pratiPregled;
  final OsveziPregled osveziPregled;
  final PromeniSacuvanu promeniSacuvanu;

  final Duration? osveziNa;

  Korisnik? _korisnik;
  StreamSubscription<SnimakPregleda?>? _pretplata;
  Timer? _tajmer;
  PonudeFilteri? _zapamceni;

  Korisnik? get korisnik => _korisnik;

  PonudeFilteri? _trenutniFilteri() => switch (state) {
    PonudeUcitane(:final filteri) => filteri,
    _ => _zapamceni,
  };

  Future<void> _pratiIspocetka(Emitter<PonudeStanje> emit, {PonudeFilteri? zapamceni}) async {
    _zapamceni = zapamceni;
    final ko = _korisnik;
    emit(const PonudeUcitavanje());
    final stara = _pretplata;
    _pretplata = pratiPregled(ko).listen((snimak) => add(_SnimakPonudaStigao(ko, snimak)));

    unawaited(stara?.cancel());
    await _osvezi(emit);
  }

  Future<void> _osvezi(Emitter<PonudeStanje> emit) async {
    final ko = _korisnik;
    try {
      await osveziPregled(ko);
    } on Exception catch (uzrok) {

      if (ko == _korisnik && state is PonudeUcitavanje) emit(PonudeGreska(uzrok));
    }
  }

  void _onSnimak(_SnimakPonudaStigao dogadjaj, Emitter<PonudeStanje> emit) {
    final snimak = dogadjaj.snimak;
    if (dogadjaj.ko != _korisnik || snimak == null) return;
    if (snimak.podaci.ponude.isEmpty) return emit(const PonudePrazne());
    emit(switch (state) {
      final PonudeUcitane trenutno => trenutno.copyWith(snimak: snimak),
      _ => PonudeUcitane(snimak: snimak, filteri: _zapamceni ?? const PonudeFilteri()),
    });
  }

  Future<void> _onSacuvanaPromenjena(SacuvanaPromenjena dogadjaj, Emitter<PonudeStanje> emit) async {
    final trenutno = state;
    final ko = _korisnik;
    if (trenutno is! PonudeUcitane || trenutno.cuvaSe != null || ko == null) return;
    final bilaSacuvana = trenutno.podaci.jeSacuvana(dogadjaj.idPonude);
    emit(trenutno.copyWith(cuvaSe: () => dogadjaj.idPonude, obavestenje: () => null));
    try {
      await promeniSacuvanu(ko: ko, idPonude: dogadjaj.idPonude);
    } on Exception catch (uzrok) {
      if (state case final PonudeUcitane posle) {
        emit(posle.copyWith(cuvaSe: () => null, obavestenje: () => CuvanjePonudeNeuspelo(uzrok)));
      }
      return;
    }
    if (state case final PonudeUcitane posle) {
      emit(
        posle.copyWith(
          cuvaSe: () => null,
          obavestenje: () => bilaSacuvana ? const PonudaUklonjena() : const PonudaSacuvana(),
        ),
      );
    }
    await _osvezi(emit);
  }

  @override
  Future<void> close() {
    _tajmer?.cancel();
    unawaited(_pretplata?.cancel());
    return super.close();
  }
}
