import 'dart:convert';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

import 'lokalna_baza.dart';

final class LokalneSesije implements SesijaRepository {
  LokalneSesije({required this.server, required this.baza});

  final SesijaRepository server;
  final LokalnaBaza baza;

  @override
  Future<Korisnik?> prijavi({required String korisnickoIme, required String lozinka}) async {
    final korisnik = await server.prijavi(korisnickoIme: korisnickoIme, lozinka: lozinka);
    if (korisnik != null) await _zapamti(korisnik);
    return korisnik;
  }

  @override
  Future<Korisnik?> trenutni() async {
    try {
      final korisnik = await server.trenutni();
      if (korisnik == null) {
        await baza.obrisiPodatkePrijave();
        return null;
      }
      await _zapamti(korisnik);
      return korisnik;
    } on GreskaRepozitorijuma catch (greska) {
      // Server ne odgovara: važi korisnik zapamćen na telefonu.
      if (greska.vrsta case VrstaKvara.nemaVeze || VrstaKvara.greskaServera) return _zapamceni();
      rethrow;
    }
  }

  @override
  Future<void> odjavi() async {
    try {
      await server.odjavi();
    } finally {
      await baza.obrisiPodatkePrijave();
    }
  }

  @override
  Stream<void> get istekle => server.istekle.asyncMap((_) => baza.obrisiPodatkePrijave());

  Future<void> _zapamti(Korisnik korisnik) async {
    final zapamcen = await _zapamceni();
    if (zapamcen != null && zapamcen.id != korisnik.id) await baza.obrisiPodatkePrijave();
    await baza
        .into(baza.prijavljeniKorisnik)
        .insertOnConflictUpdate(
          PrijavljeniKorisnikCompanion.insert(id: korisnik.id.vrednost, sadrzaj: jsonEncode(korisnik.toDto().toJson())),
        );
  }

  Future<Korisnik?> _zapamceni() async {
    final red = await baza.select(baza.prijavljeniKorisnik).getSingleOrNull();
    if (red == null) return null;
    return KorisnikDto.fromJson(jsonDecode(red.sadrzaj) as Map<String, Object?>).toDomain();
  }
}