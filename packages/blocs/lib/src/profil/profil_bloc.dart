import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';
import 'package:use_cases/use_cases.dart';

part 'profil_dogadjaj.dart';
part 'profil_stanje.dart';

final class ProfilBloc extends Bloc<ProfilDogadjaj, ProfilStanje> {
  ProfilBloc({
    required this.pratiPregled,
    required this.osveziPregled,
    required this.potvrdiOdbijanje,
    required this.povuciPrijavu,
    required this.potvrdiMesto,
    required this.odbijMesto,
    required this.obrisiPrijavu,
    required this.sacuvajProfil,
    this._korisnik,
  }) : super(const ProfilUcitavanje()) {
    on<ProfilZatrazen>((dogadjaj, emit) => _pratiIspocetka(emit));
    on<ProfilKorisnikPromenjen>((dogadjaj, emit) {
      _korisnik = dogadjaj.korisnik;
      return _pratiIspocetka(emit);
    });
    on<_SnimakProfilaStigao>(_onSnimak);
    on<ProfilOsvezen>((dogadjaj, emit) async {
      try {
        await _osvezi(emit);
      } finally {
        dogadjaj.gotovo?.complete();
      }
    });
    on<PovlacenjeZatrazeno>(
      (dogadjaj, emit) => _izvrsi<Prijava>(
        emit,
        dogadjaj: dogadjaj,
        id: dogadjaj.id,
        akcija: (ko) => povuciPrijavu(ko: ko, id: dogadjaj.id),
        uspeh: (_) => const PrijavaPovucena(),
      ),
    );
    on<PotvrdaMestaZatrazena>(
      (dogadjaj, emit) => _izvrsi<List<Prijava>>(
        emit,
        dogadjaj: dogadjaj,
        id: dogadjaj.id,
        akcija: (ko) => potvrdiMesto(ko: ko, id: dogadjaj.id),
        uspeh: (izmenjene) => MestoPotvrdjeno(brojPovucenih: izmenjene.length - 1),
      ),
    );
    on<OdbijanjeMestaZatrazeno>(
      (dogadjaj, emit) => _izvrsi<Prijava>(
        emit,
        dogadjaj: dogadjaj,
        id: dogadjaj.id,
        akcija: (ko) => odbijMesto(ko: ko, id: dogadjaj.id),
        uspeh: (_) => const MestoOdbijeno(),
      ),
    );
    on<BrisanjeZatrazeno>(
      (dogadjaj, emit) => _izvrsi<Prijava>(
        emit,
        dogadjaj: dogadjaj,
        id: dogadjaj.id,
        akcija: (ko) => obrisiPrijavu(ko: ko, id: dogadjaj.id),
        uspeh: (_) => const PrijavaObrisana(),
      ),
    );
    on<ProfilIzmenjen>(
      (dogadjaj, emit) => _izvrsi<Student>(
        emit,
        dogadjaj: dogadjaj,
        akcija: (ko) => sacuvajProfil(ko: ko, student: dogadjaj.student),
        uspeh: (_) => const ProfilSacuvan(),
      ),
    );
    on<OdbijanjePotvrdjeno>((dogadjaj, emit) => potvrdiOdbijanje(dogadjaj.kljuc));
    on<PrikazProfilaPromenjen>((dogadjaj, emit) {
      if (state case final ProfilSaPodacima trenutno) emit(trenutno.copyWith(prikaz: dogadjaj.prikaz));
    });
    on<ObavestenjeProfilaProcitano>((dogadjaj, emit) {
      if (state case final ProfilSaPodacima trenutno when trenutno.obavestenje != null) {
        emit(trenutno.copyWith(obavestenje: () => null));
      }
    });
  }

  final PratiPregled pratiPregled;
  final OsveziPregled osveziPregled;
  final PotvrdiOdbijanje potvrdiOdbijanje;
  final PovuciPrijavu povuciPrijavu;
  final PotvrdiMesto potvrdiMesto;
  final OdbijMesto odbijMesto;
  final ObrisiPrijavu obrisiPrijavu;
  final SacuvajProfil sacuvajProfil;

  Korisnik? _korisnik;
  StreamSubscription<SnimakPregleda?>? _pretplata;

  Korisnik? get korisnik => _korisnik;

  Future<void> _pratiIspocetka(Emitter<ProfilStanje> emit) async {
    final ko = _korisnik;
    final stara = _pretplata;
    _pretplata = null;
    if (ko == null) {
      emit(const ProfilBezPrijave());
    } else {
      emit(const ProfilUcitavanje());
      _pretplata = pratiPregled(ko).listen((snimak) => add(_SnimakProfilaStigao(ko, snimak)));
    }

    unawaited(stara?.cancel());
    if (ko != null) await _osvezi(emit);
  }

  Future<void> _osvezi(Emitter<ProfilStanje> emit) async {
    final ko = _korisnik;
    if (ko == null) return;
    try {
      await osveziPregled(ko);
    } on Exception catch (uzrok) {
      if (ko == _korisnik && state is ProfilUcitavanje) emit(ProfilGreska(uzrok));
    }
  }

  void _onSnimak(_SnimakProfilaStigao dogadjaj, Emitter<ProfilStanje> emit) {
    final snimak = dogadjaj.snimak;
    if (dogadjaj.ko != _korisnik || snimak == null) return;
    emit(switch (state) {
      final ProfilSaPodacima trenutno => trenutno.copyWith(snimak: snimak),
      _ => snimak.podaci.mojePrijave.isEmpty ? ProfilPrazan(snimak: snimak) : ProfilUcitan(snimak: snimak),
    });
  }

  Future<void> _izvrsi<T>(
    Emitter<ProfilStanje> emit, {
    required ProfilDogadjaj dogadjaj,
    IdPrijave? id,
    required Future<Rezultat<T>> Function(Korisnik ko) akcija,
    required ProfilObavestenje Function(T vrednost) uspeh,
  }) async {
    final trenutno = state;
    final ko = _korisnik;
    if (trenutno is! ProfilSaPodacima || trenutno.akcijaTraje || ko == null) return;
    emit(trenutno.copyWith(uToku: () => id, cuvaSeProfil: id == null));
    final ProfilObavestenje obavestenje;
    try {
      obavestenje = switch (await akcija(ko)) {
        Uspeh(:final vrednost) => uspeh(vrednost),
        Neuspeh(:final greska) => AkcijaOdbijena(greska),
      };
    } on Exception catch (uzrok) {
      _zavrsi(emit, AkcijaNeuspela(uzrok, akcija: dogadjaj));
      return;
    }
    _zavrsi(emit, obavestenje);
    await _osvezi(emit);
  }

  void _zavrsi(Emitter<ProfilStanje> emit, ProfilObavestenje obavestenje) {
    if (state case final ProfilSaPodacima trenutno) {
      emit(trenutno.copyWith(uToku: () => null, cuvaSeProfil: false, obavestenje: () => obavestenje));
    }
  }

  @override
  Future<void> close() {
    unawaited(_pretplata?.cancel());
    return super.close();
  }
}