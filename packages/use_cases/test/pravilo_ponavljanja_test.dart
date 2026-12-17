import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

void main() {
  group('pravilo ponavljanja (docs/pravilo_ponavljanja.md)', () {
    test('odgovor servera: uspeh izlazi iz reda, odbijanje po pravilu domena izlazi sa razlogom', () {
      expect(odlukaPosleOdgovora(const Uspeh<Object?>(null)), OdlukaReda.primljena);
      expect(odlukaPosleOdgovora(const Neuspeh<Object?>(NijePronadjeno())), OdlukaReda.odbijena);
      expect(odlukaPosleOdgovora(const Neuspeh<Object?>(NemaPravo())), OdlukaReda.odbijena);
    });

    test('kvar: nema veze, greška servera i ključ u obradi šalju se ponovo; istek zaustavlja red', () {
      GreskaRepozitorijuma kvar(VrstaKvara vrsta) => GreskaRepozitorijuma('x', vrsta: vrsta);

      expect(odlukaPosleKvara(kvar(VrstaKvara.nemaVeze)), OdlukaReda.ponovo);
      expect(odlukaPosleKvara(kvar(VrstaKvara.greskaServera)), OdlukaReda.ponovo);
      expect(odlukaPosleKvara(kvar(VrstaKvara.nedostupno)), OdlukaReda.ponovo);
      expect(odlukaPosleKvara(kvar(VrstaKvara.sesijaIstekla)), OdlukaReda.staje);
      expect(odlukaPosleKvara(kvar(VrstaKvara.odbijeno)), OdlukaReda.odbijena);
    });

    test('svaka vrsta kvara ima odluku', () {
      for (final vrsta in VrstaKvara.values) {
        expect(odlukaPosleKvara(GreskaRepozitorijuma('x', vrsta: vrsta)), isA<OdlukaReda>());
      }
    });
  });
}