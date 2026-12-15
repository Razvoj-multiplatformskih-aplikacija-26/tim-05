import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

import 'prava_i_istovremenost_test.dart' show andrej, baza, prijava, sat;
import 'test_baza.dart';

NaMreziIzvorPregleda izvorNad(TestBaza b) => NaMreziIzvorPregleda(
  ucitajPregled: UcitajPregled(ponude: b, prijave: b, studenti: b, sat: sat),
);

void main() {
  group('izvor na mrezi: snimak u memoriji', () {
    test('pre prvog osvezavanja nema snimka; posle njega tok donosi podatke i vreme osvezavanja', () async {
      final izvor = izvorNad(baza([prijava('p-1')]));
      final snimci = <SnimakPregleda?>[];
      final pretplata = izvor.prati(andrej).listen(snimci.add);
      addTearDown(pretplata.cancel);

      await Future<void>.delayed(Duration.zero);
      expect(snimci, [isNull]);

      await izvor.osvezi(andrej);
      await Future<void>.delayed(Duration.zero);

      final snimak = snimci.last!;
      expect(snimak.podaci.mojePrijave, hasLength(1));
      expect(snimak.osvezeno, sat.sada());
      expect(snimak.naMrezi, isTrue);
      expect(snimak.cekaSlanje, isEmpty);
      expect(snimak.odbijene, isEmpty);
    });

    test('novi pratilac odmah dobija poslednji snimak', () async {
      final izvor = izvorNad(baza([prijava('p-1')]));
      await izvor.osvezi(andrej);

      expect(await izvor.prati(andrej).first, isA<SnimakPregleda>());
    });

    test('osvezavanje bez veze: greska se baca, a snimak ostaje uz kvar veze', () async {
      final b = baza([prijava('p-1')]);
      final izvor = izvorNad(b);
      await izvor.osvezi(andrej);

      b.greskaSledecegZahteva = true;
      await expectLater(izvor.osvezi(andrej), throwsA(isA<GreskaRepozitorijuma>()));

      final snimak = (await izvor.prati(andrej).first)!;
      expect(snimak.naMrezi, isFalse);
      expect(snimak.kvarVeze, isA<GreskaRepozitorijuma>());
      expect(snimak.podaci.mojePrijave, hasLength(1));

      await izvor.osvezi(andrej);
      expect((await izvor.prati(andrej).first)!.naMrezi, isTrue);
    });

    test('bez veze i bez ijednog snimka: greska, a tok i dalje nema snimak', () async {
      final b = baza([prijava('p-1')])..greskaSledecegZahteva = true;
      final izvor = izvorNad(b);

      await expectLater(izvor.osvezi(andrej), throwsA(isA<GreskaRepozitorijuma>()));
      expect(await izvor.prati(andrej).first, isNull);
    });

    test('dva istovremena osvezavanja istog korisnika su jedno', () {
      final izvor = izvorNad(baza([prijava('p-1')]));

      final prvo = izvor.osvezi(andrej);
      final drugo = izvor.osvezi(andrej);

      expect(identical(prvo, drugo), isTrue);
      return prvo;
    });

    test('gost i prijavljen student imaju odvojene snimke', () async {
      final izvor = izvorNad(baza([prijava('p-1')]));
      await izvor.osvezi(null);

      expect((await izvor.prati(null).first)!.podaci.student, isNull);
      expect(await izvor.prati(andrej).first, isNull);
    });
  });

  group('use case-ovi samo prosledjuju izvoru', () {
    test('PratiPregled, OsveziPregled i PotvrdiOdbijanje', () async {
      final izvor = izvorNad(baza([prijava('p-1')]));

      await OsveziPregled(izvor: izvor)(andrej);
      expect(await PratiPregled(izvor: izvor)(andrej).first, isA<SnimakPregleda>());
      await PotvrdiOdbijanje(izvor: izvor)('kljuc-1');
    });
  });

  test('operacije iz reda: ista operacija je jednaka po sadrzaju (za poredjenje u testovima i stanju)', () {
    final pismo = MotivacionoPismo.proveri('Želim da studiram u Milanu.').vrednostIliNull!;
    expect(const PovlacenjePrijave(IdPrijave('p-1')), const PovlacenjePrijave(IdPrijave('p-1')));
    expect(
      NoviNacrt(const IdPrijave('lokalna-1'), idPonude: const IdPonude('po-1'), pismo: pismo),
      NoviNacrt(const IdPrijave('lokalna-1'), idPonude: const IdPonude('po-1'), pismo: pismo),
    );
    expect(
      IzmenaNacrta(const IdPrijave('p-1'), pismo: pismo, napomena: 'a'),
      isNot(IzmenaNacrta(const IdPrijave('p-1'), pismo: pismo, napomena: 'b')),
    );
  });
}
