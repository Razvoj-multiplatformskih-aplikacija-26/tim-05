import 'package:api_client/api_client.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:use_cases/use_cases.dart';

import 'podaci/lazna_baza.dart';
import 'podaci/lazne_sesije.dart';
import 'podaci/lazni_podaci.dart';
import 'podaci/lokalno/lokalna_baza.dart';
import 'podaci/lokalno/lokalne_sesije.dart';
import 'podaci/lokalno/lokalni_izvor_pregleda.dart';
import 'podaci/prazna_baza.dart';
import 'podaci/podsetnici_uredjaja.dart';

final class ZavisnostiAplikacije {
  ZavisnostiAplikacije({
    required this.sat,
    required PonudaRepository ponude,
    required PrijavaRepository prijave,
    required StudentRepository studenti,
    required SesijaRepository sesije,
    IzvorPregleda? izvor,
    PodsetniciZaRok? podsetnici,
    this.osvezavanje,
    this.laznaBaza,
    this.lazneSesije,
  }) : izvor =
           izvor ??
           NaMreziIzvorPregleda(
             ucitajPregled: UcitajPregled(ponude: ponude, prijave: prijave, studenti: studenti, sat: sat),
           ),
       sacuvajPrijavu = SacuvajPrijavu(ponude: ponude, prijave: prijave, studenti: studenti, sat: sat),
       povuciPrijavu = PovuciPrijavu(ponude: ponude, prijave: prijave, sat: sat),
       potvrdiMesto = PotvrdiMesto(ponude: ponude, prijave: prijave, sat: sat),
       odbijMesto = OdbijMesto(ponude: ponude, prijave: prijave, sat: sat),
       obrisiPrijavu = ObrisiPrijavu(ponude: ponude, prijave: prijave),
       promeniSacuvanu = PromeniSacuvanu(studenti: studenti),
       sacuvajProfil = SacuvajProfil(studenti: studenti),
       zakaziPodsetnik = ZakaziPodsetnik(
         podsetnici: podsetnici ?? PodsetniciUredjaja(),
         sat: sat,
         zaProbu: _podsetnikOdmah ? Duration.zero : null,
       ),
       prijaviSe = PrijaviSe(sesije: sesije),
       obnoviSesiju = ObnoviSesiju(sesije: sesije),
       odjaviSe = OdjaviSe(sesije: sesije),
       istekleSesije = sesije.istekle;

  factory ZavisnostiAplikacije.server({
    required Uri adresa,
    required TokenStore tokeni,
    Sat sat = const SistemskiSat(),
  }) {
    final api = ApiKlijent(adresa: adresa, tokeni: tokeni);
    final ponude = HttpPonudaRepository(api);
    final prijave = HttpPrijavaRepository(api);
    final studenti = HttpStudentRepository(api);
    final baza = LokalnaBaza(driftDatabase(name: 'erasmusgo'));
    final lokalno = LokalniIzvorPregleda(
      baza: baza,
      ucitajPregled: UcitajPregled(ponude: ponude, prijave: prijave, studenti: studenti, sat: sat),
      server: prijave,
      slanje: prijave,
      sat: sat,
    );
    return ZavisnostiAplikacije(
      sat: sat,
      ponude: ponude,
      prijave: lokalno,
      studenti: studenti,
      sesije: LokalneSesije(server: HttpSesijaRepository(api), baza: baza),
      izvor: lokalno,
      osvezavanje: const Duration(seconds: 30),
    );
  }

  factory ZavisnostiAplikacije.lazne({
    Sat sat = const SistemskiSat(),
    Duration? kasnjenje,
    bool prijavljen = true,
    PodsetniciZaRok? podsetnici,
  }) {
    final baza = kasnjenje == null ? LaznaBaza() : LaznaBaza(kasnjenje: kasnjenje);
    final sesije = LazneSesije(prijavljen: prijavljen ? pocetniKorisnik : null);
    return ZavisnostiAplikacije(
      sat: sat,
      ponude: baza,
      prijave: baza,
      studenti: baza,
      sesije: sesije,
      podsetnici: podsetnici,
      laznaBaza: baza,
      lazneSesije: sesije,
    );
  }

  factory ZavisnostiAplikacije.prazne({Sat sat = const SistemskiSat()}) {
    final baza = PraznaBaza(student: pocetniStudent);
    return ZavisnostiAplikacije(
      sat: sat,
      ponude: baza,
      prijave: baza,
      studenti: baza,
      sesije: LazneSesije(prijavljen: pocetniKorisnik),
    );
  }

  final Sat sat;

  final IzvorPregleda izvor;

  final Duration? osvezavanje;

  late final pratiPregled = PratiPregled(izvor: izvor);
  late final osveziPregled = OsveziPregled(izvor: izvor);
  late final potvrdiOdbijanje = PotvrdiOdbijanje(izvor: izvor);
  final SacuvajPrijavu sacuvajPrijavu;
  final PovuciPrijavu povuciPrijavu;
  final PotvrdiMesto potvrdiMesto;
  final OdbijMesto odbijMesto;
  final ObrisiPrijavu obrisiPrijavu;
  final PromeniSacuvanu promeniSacuvanu;
  final SacuvajProfil sacuvajProfil;
  
  final ZakaziPodsetnik zakaziPodsetnik;

  static const _podsetnikOdmah = bool.fromEnvironment('PODSETNIK_ODMAH');

  final PrijaviSe prijaviSe;
  final ObnoviSesiju obnoviSesiju;
  final OdjaviSe odjaviSe;

  final Stream<void> istekleSesije;

  final LaznaBaza? laznaBaza;
  final LazneSesije? lazneSesije;
}