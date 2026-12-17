import 'package:domain/domain.dart';

import 'greska_repozitorijuma.dart';


enum OdlukaReda {
  primljena,

  odbijena,

  ponovo,

  staje,
}

OdlukaReda odlukaPosleOdgovora(Rezultat<Object?> odgovor) => switch (odgovor) {
  Uspeh() => OdlukaReda.primljena,
  Neuspeh() => OdlukaReda.odbijena,
};

OdlukaReda odlukaPosleKvara(Object kvar) => switch (kvar) {
  GreskaRepozitorijuma(vrsta: VrstaKvara.sesijaIstekla) => OdlukaReda.staje,
  GreskaRepozitorijuma(vrsta: VrstaKvara.odbijeno) => OdlukaReda.odbijena,
  _ => OdlukaReda.ponovo,
};