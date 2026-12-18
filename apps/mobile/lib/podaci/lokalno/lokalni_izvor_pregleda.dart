import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:use_cases/use_cases.dart';

import 'lokalna_baza.dart';

final class LokalniIzvorPregleda implements IzvorPregleda, PrijavaRepository {
  LokalniIzvorPregleda({
    required this.baza,
    required this.ucitajPregled,
    required this.server,
    required this.slanje,
    required this.sat,
    Random? slucajno,
  }) : _slucajno = slucajno ?? Random.secure();

  final LokalnaBaza baza;

  final UcitajPregled ucitajPregled;

  // Prijave na serveru (HTTP): za radnje koje rade samo uz mrežu.
  final PrijavaRepository server;

  // Slanje operacije iz reda, sa ključem.
  final SlanjeOperacija slanje;
  final Sat sat;
  final Random _slucajno;

  static const _javno = 'javno';

  final _kvarovi = <IdKorisnika?, Object>{};
  final _promeneKvara = StreamController<IdKorisnika?>.broadcast();
  final _uToku = <IdKorisnika?, Future<void>>{};
  Future<void>? _slanjeUToku;
  var _posaljiPonovo = false;

  // pregled

  @override
  Stream<SnimakPregleda?> prati(Korisnik? ko) {
    final kljuc = ko?.id;
    return _izBaze(ko)
        .combineLatest(_red(ko).watch(), (snimak, red) => (snimak, red))
        .combineLatest(_kvarZa(kljuc), (sr, kvar) => _saRedom(sr.$1, sr.$2)?.copyWith(kvarVeze: () => kvar));
  }

  @override
  Future<void> osvezi(Korisnik? ko) {
    final kljuc = ko?.id;
    return _uToku[kljuc] ??= _osvezi(ko).whenComplete(() {
      _uToku.remove(kljuc);
    });
  }

  @override
  Future<void> potvrdiOdbijanje(String kljuc) =>
      (baza.delete(baza.redOperacija)..where((o) => o.kljuc.equals(kljuc) & o.problem.isNotNull())).go();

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
    // Veza radi: red šalje bez akcije korisnika.
    await posalji();
  }

  // prijave (PrijavaRepository)

  @override
  Future<Prijava?> prijava(IdPrijave id) async {
    final red = await (baza.select(baza.sacuvanePrijave)..where((p) => p.id.equals(id.vrednost))).getSingleOrNull();
    if (red == null) return server.prijava(id);
    return PrijavaDto.fromJson(_objekat(red.sadrzaj)).toDomain();
  }
  
  @override
  Future<Rezultat<Prijava>> sacuvaj(Prijava nova, {required StanjePrijave iz}) async {
    final operacija = switch ((nova.stanje, iz)) {
      (Povucena(), Prihvacena()) => null,
      (Povucena(), _) => PovlacenjePrijave(nova.id),
      (UPripremi(), UPripremi()) => IzmenaNacrta(nova.id, pismo: nova.motivacionoPismo, napomena: nova.napomena),
      _ => null,
    };
    if (operacija == null) {
      await _posleReda([nova.id]);
      return server.sacuvaj(nova, iz: iz);
    }
    await _uRed(nova, operacija);
    return Uspeh(nova);
  }

  @override
  Future<Rezultat<Prijava>> napravi(Prijava nova) async {
    if (nova.stanje is! UPripremi) return server.napravi(nova);
    final nacrt = Prijava(
      id: IdPrijave(uuidV4(_slucajno)),
      idStudenta: nova.idStudenta,
      idPonude: nova.idPonude,
      motivacionoPismo: nova.motivacionoPismo,
      napomena: nova.napomena,
      napravljena: nova.napravljena,
    );
    await _uRed(
      nacrt,
      NoviNacrt(nacrt.id, idPonude: nacrt.idPonude, pismo: nacrt.motivacionoPismo, napomena: nacrt.napomena),
    );
    return Uspeh(nacrt);
  }

  @override
  Future<List<Prijava>> prijaveStudenta(IdKorisnika idStudenta) async {
    final List<Prijava> naServeru;
    try {
      naServeru = await server.prijaveStudenta(idStudenta);
    } on GreskaRepozitorijuma catch (kvar) {
      if (odlukaPosleKvara(kvar) != OdlukaReda.ponovo) rethrow;
      return _naTelefonu(idStudenta);
    }
    final cekaju = await _cekaju();
    final cekajuSlanje = [
      for (final p in await _naTelefonu(idStudenta))
        if (cekaju.contains(p.id.vrednost)) p,
    ];
    final ideviNaTelefonu = {for (final p in cekajuSlanje) p.id};
    return [
      for (final p in naServeru)
        if (!ideviNaTelefonu.contains(p.id)) p,
      ...cekajuSlanje,
    ];
  }

  @override
  Future<List<Prijava>> prijaveNaPonudeUniverziteta(IdUniverziteta idUniverziteta) =>
      server.prijaveNaPonudeUniverziteta(idUniverziteta);

  @override
  Future<Rezultat<List<Prijava>>> potvrdiMesto(Prijava potvrdjena, {required List<Prijava> povucene}) async {
    await _posleReda([potvrdjena.id, for (final p in povucene) p.id]);
    return server.potvrdiMesto(potvrdjena, povucene: povucene);
  }

  @override
  Future<void> obrisi(IdPrijave id) async {
    await _posleReda([id]);
    return server.obrisi(id);
  }

  Future<void> _uRed(Prijava prijava, OperacijaPrijave operacija) async {
    await baza.transaction(() async {
      final ko = await _zapamceni();
      if (ko == null) {
        throw const GreskaRepozitorijuma('Niko nije prijavljen', vrsta: VrstaKvara.sesijaIstekla);
      }
      await _sacuvajPrijavu(prijava);
      await baza
          .into(baza.redOperacija)
          .insert(
            RedOperacijaCompanion.insert(
              kljuc: uuidV4(_slucajno),
              idKorisnika: ko,
              idPrijave: prijava.id.vrednost,
              operacija: jsonEncode(_uJson(operacija)),
              napravljena: sat.sada(),
            ),
          );
    });
    unawaited(posalji());
  }

  Future<void> _posleReda(List<IdPrijave> idevi) async {
    bool cekaNeka(Set<String> cekaju) => idevi.any((id) => cekaju.contains(id.vrednost));
    if (!cekaNeka(await _cekaju())) return;
    await posalji();
    if (cekaNeka(await _cekaju())) {
      throw const GreskaRepozitorijuma('Izmena ove prijave još čeka slanje', vrsta: VrstaKvara.nemaVeze);
    }
  }

  // red
 /// Šalje operacije iz reda, jednu po jednu, najstariju prvu, samo za prijavljenog korisnika.
  Future<void> posalji() {
    _posaljiPonovo = _slanjeUToku != null;
    return _slanjeUToku ??= _posaljiSve().whenComplete(() {
      _slanjeUToku = null;
    });
  }

  Future<void> _posaljiSve() async {
    do {
      _posaljiPonovo = false;
      while (await _posaljiSledecu()) {}
    } while (_posaljiPonovo);
  }

  Future<bool> _posaljiSledecu() async {
    final ko = await _zapamceni();
    if (ko == null) return false;
    final sledeca =
        await (baza.select(baza.redOperacija)
              ..where((o) => o.idKorisnika.equals(ko) & o.problem.isNull())
              ..orderBy([(o) => OrderingTerm.asc(o.id)])
              ..limit(1))
            .getSingleOrNull();
    if (sledeca == null) return false;
    final Rezultat<Prijava> odgovor;
    try {
      odgovor = await slanje.posalji(_izJsona(_objekat(sledeca.operacija)), kljuc: sledeca.kljuc);
    } on Exception catch (kvar) {
      if (odlukaPosleKvara(kvar) == OdlukaReda.odbijena) {
        await _odbij(sledeca, ProblemDto(status: 400, code: 'refused', title: '$kvar'));
        return true;
      }
      // Ponovo ili staje: operacija ostaje prva u redu, a slanje se nastavlja pri sledećoj prilici.
      return false;
    }
    if (odlukaPosleOdgovora(odgovor) == OdlukaReda.primljena) {
      final prijava = odgovor.vrednostIliNull!;
      await baza.transaction(() async {
        await (baza.delete(baza.redOperacija)..where((o) => o.id.equals(sledeca.id))).go();
        if (!(await _cekaju()).contains(prijava.id.vrednost)) await _sacuvajPrijavu(prijava);
      });
    } else {
      await _odbij(sledeca, odgovor.greskaIliNull!.toProblem());
    }
    return true;
  }
  // Odbijena operacija izlazi iz reda (ostaje samo kao obaveštenje), a prijava se vraća na stanje sa servera.
  Future<void> _odbij(RedOperacijaData operacija, ProblemDto problem) async {
    await (baza.update(baza.redOperacija)..where((o) => o.id.equals(operacija.id))).write(
      RedOperacijaCompanion(problem: Value(jsonEncode(problem.toJson()))),
    );
    try {
      final naServeru = await server.prijava(IdPrijave(operacija.idPrijave));
      if (naServeru != null) {
        await _sacuvajPrijavu(naServeru);
      } else {
        await (baza.delete(baza.sacuvanePrijave)..where((p) => p.id.equals(operacija.idPrijave))).go();
      }
    } on GreskaRepozitorijuma {
      // Sledeće osvežavanje donosi stanje sa servera.
    }
  }

  SimpleSelectStatement<$RedOperacijaTable, RedOperacijaData> _red(Korisnik? ko) => baza.select(baza.redOperacija)
    ..where((o) => o.idKorisnika.equals(ko?.id.vrednost ?? ''))
    ..orderBy([(o) => OrderingTerm.asc(o.id)]);

  Future<Set<String>> _cekaju() async => {
    for (final o in await (baza.select(baza.redOperacija)..where((o) => o.problem.isNull())).get()) o.idPrijave,
  };

  SnimakPregleda? _saRedom(SnimakPregleda? snimak, List<RedOperacijaData> red) {
    if (snimak == null) return null;
    return SnimakPregleda(
      snimak.podaci,
      osvezeno: snimak.osvezeno,
      cekaSlanje: {
        for (final o in red)
          if (o.problem == null) IdPrijave(o.idPrijave),
      },
      odbijene: [
        for (final o in red)
          if (o.problem case final problem?)
            OdbijenaOperacija(
              kljuc: o.kljuc,
              operacija: _izJsona(_objekat(o.operacija)),
              razlog: ProblemDto.fromJson(_objekat(problem)).toDomainError(),
            ),
      ],
    );
  }

  static Map<String, Object?> _uJson(OperacijaPrijave operacija) => switch (operacija) {
    PovlacenjePrijave(:final idPrijave) => {'vrsta': 'povlacenje', 'idPrijave': idPrijave.vrednost},
    NoviNacrt(:final idPrijave, :final idPonude, :final pismo, :final napomena) => {
      'vrsta': 'noviNacrt',
      'idPrijave': idPrijave.vrednost,
      'idPonude': idPonude.vrednost,
      'pismo': pismo.tekst,
      'napomena': ?napomena,
    },
    IzmenaNacrta(:final idPrijave, :final pismo, :final napomena) => {
      'vrsta': 'izmenaNacrta',
      'idPrijave': idPrijave.vrednost,
      'pismo': pismo.tekst,
      'napomena': ?napomena,
    },
  };

  static OperacijaPrijave _izJsona(Map<String, Object?> json) {
    final id = IdPrijave(json['idPrijave']! as String);
    MotivacionoPismo pismo() => MotivacionoPismo.proveri(json['pismo']! as String).vrednostIliNull!;
    return switch (json['vrsta']) {
      'povlacenje' => PovlacenjePrijave(id),
      'noviNacrt' => NoviNacrt(
        id,
        idPonude: IdPonude(json['idPonude']! as String),
        pismo: pismo(),
        napomena: json['napomena'] as String?,
      ),
      'izmenaNacrta' => IzmenaNacrta(id, pismo: pismo(), napomena: json['napomena'] as String?),
      final vrsta => throw FormatException('Nepoznata operacija u redu', vrsta),
    };
  }

  // baza

  Future<String?> _zapamceni() async => (await baza.select(baza.prijavljeniKorisnik).getSingleOrNull())?.id;

  Future<List<Prijava>> _naTelefonu(IdKorisnika idStudenta) async => [
    for (final p in await (baza.select(
      baza.sacuvanePrijave,
    )..where((p) => p.idStudenta.equals(idStudenta.vrednost))).get())
      PrijavaDto.fromJson(_objekat(p.sadrzaj)).toDomain(),
  ];

  Future<void> _sacuvajPrijavu(Prijava prijava) => baza
      .into(baza.sacuvanePrijave)
      .insertOnConflictUpdate(
        SacuvanePrijaveCompanion.insert(
          id: prijava.id.vrednost,
          idStudenta: prijava.idStudenta.vrednost,
          sadrzaj: jsonEncode(prijava.toDto().toJson()),
        ),
      );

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
    final cekaju = await _cekaju();
    final naTelefonu = {
      for (final p in await (baza.select(baza.sacuvanePrijave)..where((p) => p.idStudenta.equals(idStudenta))).get())
        p.id,
    };
    final prijave = podaci.mojePrijave;
    await (baza.delete(baza.sacuvanePrijave)..where(
          (p) =>
              p.idStudenta.equals(idStudenta) &
              p.id.isNotIn([for (final prijava in prijave) prijava.id.vrednost]) &
              p.id.isNotIn(cekaju),
        ))
        .go();
    await baza.batch(
      (b) => b.insertAllOnConflictUpdate(baza.sacuvanePrijave, [
        for (final prijava in prijave)
          if (!cekaju.contains(prijava.id.vrednost) || !naTelefonu.contains(prijava.id.vrednost))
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