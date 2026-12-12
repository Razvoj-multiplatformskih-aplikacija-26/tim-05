import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

import 'prava_i_istovremenost_test.dart' show andrej, baza, koordinatorMilano, prijava, prihvacena, sat;
import 'test_baza.dart';

const koordinatorMilano2 = Korisnik(
  id: IdKorisnika('k-polimi-2'),
  korisnickoIme: 'koordinator1b',
  uloga: Uloga.koordinator,
  idUniverziteta: IdUniverziteta('u-polimi'),
);

const id = IdPrijave('p-1');

typedef Operacija = Future<Rezultat<Prijava>> Function(TestBaza b, Korisnik koordinator);

final operacije = <String, Operacija>{
  'povuci': (b, _) => PovuciPrijavu(ponude: b, prijave: b, sat: sat)(ko: andrej, id: id),
  'prihvati': (b, k) => PrihvatiPrijavu(ponude: b, prijave: b, sat: sat)(ko: k, id: id),
  'lista': (b, k) => StaviNaListuCekanja(ponude: b, prijave: b, sat: sat)(ko: k, id: id),
  'odbij': (b, k) => OdbijPrijavu(ponude: b, prijave: b, sat: sat)(ko: k, id: id, razlog: 'Popunjena mesta.'),
};

void main() {
  group('pravilo sukoba (docs/pravilo_sukoba.md): važi izmena koja prva stigne na server', () {
    test('tabela ishoda: dve operacije nad istom poslatom prijavom', () async {
      const ocekivano = {
        ('povuci', 'povuci'): ('ista namera', Povucena),
        ('povuci', 'prihvati'): ('odbijena', Povucena),
        ('povuci', 'lista'): ('odbijena', Povucena),
        ('povuci', 'odbij'): ('odbijena', Povucena),
        ('prihvati', 'povuci'): ('prolazi', Povucena),
        ('prihvati', 'prihvati'): ('ista namera', Prihvacena),
        ('prihvati', 'lista'): ('odbijena', Prihvacena),
        ('prihvati', 'odbij'): ('odbijena', Prihvacena),
        ('lista', 'povuci'): ('prolazi', Povucena),
        ('lista', 'prihvati'): ('prolazi', Prihvacena),
        ('lista', 'lista'): ('ista namera', NaListiCekanja),
        ('lista', 'odbij'): ('prolazi', Odbijena),
        ('odbij', 'povuci'): ('odbijena', Odbijena),
        ('odbij', 'prihvati'): ('odbijena', Odbijena),
        ('odbij', 'lista'): ('odbijena', Odbijena),
        ('odbij', 'odbij'): ('ista namera', Odbijena),
      };

      final dobijeno = <(String, String), (String, Type)>{};
      for (final MapEntry(key: prva, value: prvaOperacija) in operacije.entries) {
        for (final MapEntry(key: druga, value: drugaOperacija) in operacije.entries) {
          final b = baza([prijava('p-1')]);
          expect((await prvaOperacija(b, koordinatorMilano)).jeUspeh, isTrue, reason: '$prva nad poslatom');
          final posle = b.prijave.single.stanje;

          final rezultat = await drugaOperacija(b, koordinatorMilano2);
          final stanje = b.prijave.single.stanje;
          final ishod = switch (rezultat) {
            Uspeh() when stanje == posle => 'ista namera',
            Uspeh() => 'prolazi',
            Neuspeh(greska: NedozvoljenPrelaz()) => 'odbijena',
            Neuspeh(:final greska) => 'neočekivano: $greska',
          };
          dobijeno[(prva, druga)] = (ishod, stanje.runtimeType);
        }
      }

      expect(dobijeno, ocekivano);
    });

    test('odbijena operacija nosi stanje sa servera i razlog koordinatora', () async {
      final b = baza([prijava('p-1')]);
      await operacije['odbij']!(b, koordinatorMilano);

      final rezultat = await operacije['povuci']!(b, koordinatorMilano);

      expect(
        rezultat.greskaIliNull,
        isA<NedozvoljenPrelaz>()
            .having((g) => g.iz, 'iz', isA<Odbijena>().having((s) => s.razlog, 'razlog', 'Popunjena mesta.'))
            .having((g) => g.u, 'u', isA<Povucena>()),
      );
    });
  });

  group('ista namera nije sukob: uspeh, bez nove izmene', () {
    test('povlačenje već povučene prijave vraća stanje sa servera (vreme prvog povlačenja)', () async {
      final prvo = Povucena(kada: DateTime(2026, 10, 25));
      final b = baza([prijava('p-1', stanje: prvo)]);

      final rezultat = await operacije['povuci']!(b, koordinatorMilano);

      expect(rezultat.vrednostIliNull?.stanje, prvo);
      expect(b.prijave.single.stanje, prvo);
    });

    test('drugi uređaj povuče prijavu između čitanja i upisa: ponovno čitanje, pa ista namera', () async {
      final b = baza([prijava('p-1')]);
      final drugiUredjaj = Povucena(kada: DateTime(2026, 10, 30));
      b.preSledecegUpisa = (baza) => baza.postavi(prijava('p-1', stanje: drugiUredjaj));

      final rezultat = await operacije['povuci']!(b, koordinatorMilano);

      expect(rezultat.vrednostIliNull?.stanje, drugiUredjaj);
      expect(b.prijave.single.stanje, drugiUredjaj);
    });

    test('dva koordinatora istovremeno prihvate: oba dobijaju uspeh, prvi odlučilac ostaje upisan', () async {
      final b = baza([prijava('p-1')]);
      b.preSledecegUpisa = (baza) => baza.postavi(prijava('p-1', stanje: prihvacena));

      final rezultat = await operacije['prihvati']!(b, koordinatorMilano2);

      expect(rezultat.vrednostIliNull?.stanje, prihvacena);
      expect((b.prijave.single.stanje as Prihvacena).odlucio, koordinatorMilano.id);
    });

    test('potvrda već potvrđenog mesta je uspeh i ništa ne menja', () async {
      final potvrdjena = Potvrdjena(kada: DateTime(2026, 11, 1));
      final b = baza([prijava('p-1', stanje: potvrdjena)]);

      final rezultat = await PotvrdiMesto(ponude: b, prijave: b, sat: sat)(ko: andrej, id: id);

      expect(rezultat.vrednostIliNull?.map((p) => p.stanje), [potvrdjena]);
      expect(b.prijave.single.stanje, potvrdjena);
    });

    test('ista namera ne otkriva tuđu prijavu: drugi student i dalje dobija NijePronadjeno', () async {
      const marko = Korisnik(id: IdKorisnika('s-2'), korisnickoIme: 'student2', uloga: Uloga.student);
      final b = baza([prijava('p-1', stanje: Povucena(kada: DateTime(2026, 10, 25)))]);

      final rezultat = await PovuciPrijavu(ponude: b, prijave: b, sat: sat)(ko: marko, id: id);

      expect(rezultat.greskaIliNull, isA<NijePronadjeno>());
    });
  });
}