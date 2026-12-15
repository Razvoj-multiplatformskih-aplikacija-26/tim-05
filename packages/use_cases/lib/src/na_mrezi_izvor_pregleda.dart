import 'dart:async';

import 'package:domain/domain.dart';

import 'ports/izvor_pregleda.dart';
import 'ucitaj_pregled.dart';

final class NaMreziIzvorPregleda implements IzvorPregleda {
  NaMreziIzvorPregleda({required this.ucitajPregled});

  final UcitajPregled ucitajPregled;

  final _snimci = <IdKorisnika?, SnimakPregleda>{};
  final _promene = StreamController<(IdKorisnika?, SnimakPregleda)>.broadcast();
  final _uToku = <IdKorisnika?, Future<void>>{};

  @override
  Stream<SnimakPregleda?> prati(Korisnik? ko) => Stream.multi((slusalac) {
    final kljuc = ko?.id;
    slusalac.add(_snimci[kljuc]);
    final promene = _promene.stream.where((p) => p.$1 == kljuc).listen((p) => slusalac.add(p.$2));
    slusalac.onCancel = promene.cancel;
  });

  @override
  Future<void> osvezi(Korisnik? ko) {
    final kljuc = ko?.id;
    return _uToku[kljuc] ??= _osvezi(ko).whenComplete(() {
      _uToku.remove(kljuc);
    });
  }

  Future<void> _osvezi(Korisnik? ko) async {
    final kljuc = ko?.id;
    try {
      final podaci = await ucitajPregled(ko);
      _objavi(kljuc, SnimakPregleda(podaci, osvezeno: podaci.sada));
    } on Exception catch (uzrok) {
      if (_snimci[kljuc] case final stari?) _objavi(kljuc, stari.copyWith(kvarVeze: () => uzrok));
      rethrow;
    }
  }

  void _objavi(IdKorisnika? kljuc, SnimakPregleda snimak) {
    _snimci[kljuc] = snimak;
    _promene.add((kljuc, snimak));
  }

  @override
  Future<void> potvrdiOdbijanje(String kljuc) async {}
}
