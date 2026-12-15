import 'dart:async';
import 'dart:convert';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:use_cases/use_cases.dart';

import 'lokalna_baza.dart';


final class LokalniIzvorPregleda implements IzvorPregleda {
  LokalniIzvorPregleda({required this.baza, required this.ucitajPregled, required this.sat});

  final LokalnaBaza baza;

  final UcitajPregled ucitajPregled;
  final Sat sat;

  static const _javno = 'javno';

  final _kvarovi = <IdKorisnika?, Object>{};
  final _promeneKvara = StreamController<IdKorisnika?>.broadcast();
  final _uToku = <IdKorisnika?, Future<void>>{};

  @override
  Stream<SnimakPregleda?> prati(Korisnik? ko) {
    final kljuc = ko?.id;
    return _izBaze(ko).combineLatest(_kvarZa(kljuc), (snimak, kvar) => snimak?.copyWith(kvarVeze: () => kvar));
  }

  @override
  Future<void> osvezi(Korisnik? ko) {
    final kljuc = ko?.id;
    return _uToku[kljuc] ??= _osvezi(ko).whenComplete(() {
      _uToku.remove(kljuc);
    });
  }

  @override
  Future<void> potvrdiOdbijanje(String kljuc) async {}

  Future<void> _osvezi(Korisnik? ko) async {
    final kljuc = ko?.id;
    final PregledPodataka podaci;
    try {
      podaci = await ucitajPregled(ko);
    } on Exception catch (uzrok) {
      _postaviKvar(kljuc, uzrok);
      rethrow;
    }
    await _upisi(ko, podaci);
    _postaviKvar(kljuc, null);
  }

  Future<void> _upisi(Korisnik? ko, PregledPodataka podaci) => baza.transaction(() async {
    final sada = sat.sada();
    await baza
        .into(baza.javniPodaci)
        .insertOnConflictUpdate(
          JavniPodaciCompanion.insert(
            kljuc: _javno,
            ponude: jsonEncode([
              for (final p in podaci.ponude) p.toDto(zauzeto: podaci.zauzetaMesta[p.id] ?? 0).toJson(),
            ]),
            univerziteti: jsonEncode([for (final u in podaci.univerziteti) u.toDto().toJson()]),
            osvezeno: sada,
          ),
        );
    final student = podaci.student;
    if (ko == null || student == null) return;
    final idStudenta = ko.id.vrednost;
    await baza
        .into(baza.podaciStudenta)
        .insertOnConflictUpdate(
          PodaciStudentaCompanion.insert(
            idStudenta: idStudenta,
            student: jsonEncode(student.toDto().toJson()),
            sacuvane: jsonEncode([for (final id in podaci.sacuvane) id.vrednost]),
            osvezeno: sada,
          ),
        );
    final prijave = podaci.mojePrijave;
    await (baza.delete(baza.sacuvanePrijave)..where(
          (p) => p.idStudenta.equals(idStudenta) & p.id.isNotIn([for (final prijava in prijave) prijava.id.vrednost]),
        ))
        .go();
    await baza.batch(
      (b) => b.insertAllOnConflictUpdate(baza.sacuvanePrijave, [
        for (final prijava in prijave)
          SacuvanePrijaveCompanion.insert(
            id: prijava.id.vrednost,
            idStudenta: idStudenta,
            sadrzaj: jsonEncode(prijava.toDto().toJson()),
          ),
      ]),
    );
  });

  Stream<SnimakPregleda?> _izBaze(Korisnik? ko) {
    final javno = (baza.select(baza.javniPodaci)..where((j) => j.kljuc.equals(_javno))).watchSingleOrNull();
    if (ko == null) {
      return javno.map((j) => j == null ? null : _snimak(j, student: null, prijave: const []));
    }
    final idStudenta = ko.id.vrednost;
    final student = (baza.select(
      baza.podaciStudenta,
    )..where((s) => s.idStudenta.equals(idStudenta))).watchSingleOrNull();
    final prijave = (baza.select(baza.sacuvanePrijave)..where((p) => p.idStudenta.equals(idStudenta))).watch();
    return javno
        .combineLatest(student, (j, s) => (j, s))
        .combineLatest(prijave, (js, p) => (js.$1, js.$2, p))
        .map(
          (r) => switch (r) {
            (final j?, final s?, final p) => _snimak(j, student: s, prijave: p),
            _ => null,
          },
        );
  }

  SnimakPregleda _snimak(
    JavniPodaciData javno, {
    required PodaciStudentaData? student,
    required List<SacuvanePrijaveData> prijave,
  }) {
    final ponude = [for (final o in _lista(javno.ponude)) PonudaDto.fromJson(o)];
    return SnimakPregleda(
      PregledPodataka(
        student: switch (student) {
          null => null,
          final s => switch (StudentDto.fromJson(_objekat(s.student)).toDomain()) {
            Uspeh(:final vrednost) => vrednost,
            Neuspeh(:final greska) => throw FormatException('Profil u lokalnoj bazi krši pravilo domena', greska),
          },
        },
        univerziteti: [for (final o in _lista(javno.univerziteti)) UniverzitetDto.fromJson(o).toDomain()],
        ponude: [for (final p in ponude) p.toDomain()],
        prijaveStudenta: [for (final p in prijave) PrijavaDto.fromJson(_objekat(p.sadrzaj)).toDomain()],
        zauzetaMesta: zauzetaMestaIz(ponude),
        sacuvane: {
          if (student != null)
            for (final id in jsonDecode(student.sacuvane) as List<Object?>) IdPonude(id! as String),
        },
        sada: sat.sada(),
      ),
      osvezeno: student?.osvezeno ?? javno.osvezeno,
    );
  }

  Stream<Object?> _kvarZa(IdKorisnika? kljuc) => Stream.multi((slusalac) {
    slusalac.add(_kvarovi[kljuc]);
    final promene = _promeneKvara.stream.where((k) => k == kljuc).listen((_) => slusalac.add(_kvarovi[kljuc]));
    slusalac.onCancel = promene.cancel;
  });

  void _postaviKvar(IdKorisnika? kljuc, Object? kvar) {
    if (kvar == null && !_kvarovi.containsKey(kljuc)) return;
    if (kvar == null) {
      _kvarovi.remove(kljuc);
    } else {
      _kvarovi[kljuc] = kvar;
    }
    _promeneKvara.add(kljuc);
  }

  static Map<String, Object?> _objekat(String json) => jsonDecode(json) as Map<String, Object?>;

  static List<Map<String, Object?>> _lista(String json) => [
    for (final o in jsonDecode(json) as List<Object?>) o! as Map<String, Object?>,
  ];
}
