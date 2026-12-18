import 'package:use_cases/use_cases.dart';

const porukaNemaVeze = 'Nema veze sa serverom.';
const porukaSesijaIstekla = 'Prijava je istekla. Prijavite se ponovo.';


String porukaKvara(Object? uzrok) => switch (uzrok) {
  GreskaRepozitorijuma(vrsta: VrstaKvara.nemaVeze) => porukaNemaVeze,
  GreskaRepozitorijuma(vrsta: VrstaKvara.greskaServera) => 'Greška na serveru.',
  GreskaRepozitorijuma(vrsta: VrstaKvara.odbijeno) => 'Server nije prihvatio zahtev.',
  GreskaRepozitorijuma(vrsta: VrstaKvara.sesijaIstekla) => porukaSesijaIstekla,
  _ => 'Podaci trenutno nisu dostupni.',
};

bool bezVeze(Object? uzrok) => uzrok is GreskaRepozitorijuma && uzrok.vrsta == VrstaKvara.nemaVeze;

String porukaKvaraSamoUzMrezu(Object? uzrok, String zasto) =>
    bezVeze(uzrok) ? '${porukaKvara(uzrok)} $zasto' : porukaKvara(uzrok);

abstract final class SamoUzMrezu {
  static const prijavaNaNalog = 'Prijava na nalog radi samo uz mrežu, jer lozinku proverava server.';
  static const slanjePrijave = 'Slanje prijave radi samo uz mrežu, jer rok proverava server po svom vremenu.';
  static const potvrdaMesta = 'Potvrda mesta radi samo uz mrežu, jer o mestima odlučuje server.';
  static const odbijanjeMesta = 'Odbijanje mesta radi samo uz mrežu, jer oslobađa mesto o kome odlučuje server.';
  static const brisanjePrijave = 'Brisanje prijave radi samo uz mrežu, jer se prijava briše i sa servera.';
  static const izmenaProfila =
      'Profil se menja samo uz mrežu, jer od proseka i jezika zavise uslovi koje proverava server.';
  static const cuvanjePonude = 'Čuvanje ponude radi samo uz mrežu, jer se sačuvane ponude pamte na nalogu.';
  static const izmenaPoslatePrijave = 'Izmena poslate prijave radi samo uz mrežu, jer o poslatoj prijavi koordinator možda već odlučuje.';
}