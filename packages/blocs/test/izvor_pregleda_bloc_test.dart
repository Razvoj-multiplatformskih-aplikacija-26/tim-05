import 'dart:async';

import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

import 'pomocno.dart';
import 'ponude_bloc_test.dart' show ponudeNad;
import 'profil_bloc_test.dart' show profilNad;
import 'test_baza.dart';

final class RucniIzvor implements IzvorPregleda {
  final _tok = StreamController<SnimakPregleda?>.broadcast();
  SnimakPregleda? poslednji;
  Object? greskaOsvezavanja;
  final potvrdjena = <String>[];

  void objavi(SnimakPregleda? snimak) {
    poslednji = snimak;
    _tok.add(snimak);
  }

  @override
  Stream<SnimakPregleda?> prati(Korisnik? ko) => Stream.multi((s) {
    s.add(poslednji);
    final p = _tok.stream.listen(s.add);
    s.onCancel = p.cancel;
  });

  @override
  Future<void> osvezi(Korisnik? ko) async {
    if (greskaOsvezavanja case final greska?) throw greska;
  }

  @override
  Future<void> potvrdiOdbijanje(String kljuc) async => potvrdjena.add(kljuc);
}

Future<void> sacekaj() => Future<void>.delayed(Duration.zero);

void main() {
  final baza = TestBaza(
    student: student,
    ponude: [ponuda()],
    prijave: [prijava(stanje: Poslata(kada: sat.sada()))],
  );
  late PregledPodataka podaci;
  setUpAll(() async => podaci = await ucitajPregled(baza)(andrej));

  group('ekran prikazuje snimak iz izvora', () {
    test('snimak donosi i vreme osvezavanja, operacije koje cekaju slanje i odbijene operacije', () async {
      final izvor = RucniIzvor();
      final bloc = profilNad(izvor, baza)..add(const ProfilZatrazen());
      addTearDown(bloc.close);
      final odbijena = OdbijenaOperacija(
        kljuc: 'k-1',
        operacija: const PovlacenjePrijave(IdPrijave('p-1')),
        razlog: NedozvoljenPrelaz(
          iz: Odbijena(odlucio: const IdKorisnika('k-1'), kada: sat.sada(), razlog: 'Popunjeno.'),
          u: Povucena(kada: sat.sada()),
        ),
      );

      izvor.objavi(
        SnimakPregleda(
          podaci,
          osvezeno: DateTime(2026, 11, 1, 9),
          cekaSlanje: {const IdPrijave('p-1')},
          odbijene: [odbijena],
        ),
      );
      final stanje = await bloc.stream.firstWhere((s) => s is ProfilUcitan) as ProfilUcitan;

      expect(stanje.snimak.osvezeno, DateTime(2026, 11, 1, 9));
      expect(stanje.snimak.cekaSlanje, {const IdPrijave('p-1')});
      expect(stanje.snimak.odbijene, [odbijena]);
    });

    test('„U redu" na poruci o odbijanju javlja izvoru koja je poruka procitana', () async {
      final izvor = RucniIzvor();
      final bloc = profilNad(izvor, baza)..add(const OdbijanjePotvrdjeno('k-1'));
      addTearDown(bloc.close);
      await sacekaj();

      expect(izvor.potvrdjena, ['k-1']);
    });

    test('kvar veze iz snimka: podaci ostaju, a stanje kaze da je van mreze', () async {
      final izvor = RucniIzvor();
      final bloc = profilNad(izvor, baza)..add(const ProfilZatrazen());
      addTearDown(bloc.close);
      izvor.objavi(SnimakPregleda(podaci, osvezeno: sat.sada()));
      await bloc.stream.firstWhere((s) => s is ProfilUcitan);

      izvor.objavi(SnimakPregleda(podaci, osvezeno: sat.sada(), kvarVeze: const GreskaRepozitorijuma('x')));
      final stanje = await bloc.stream.firstWhere((s) => s is ProfilUcitan && !s.snimak.naMrezi) as ProfilUcitan;

      expect(stanje.podaci.mojePrijave, hasLength(1));
    });

    test('prvo osvezavanje ne uspe i snimka nema: greska; kada snimak stigne, ekran prikazuje podatke', () async {
      final izvor = RucniIzvor()..greskaOsvezavanja = const GreskaRepozitorijuma('x', vrsta: VrstaKvara.nemaVeze);
      final bloc = profilNad(izvor, baza)..add(const ProfilZatrazen());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s is ProfilGreska);

      izvor.objavi(SnimakPregleda(podaci, osvezeno: sat.sada()));

      await bloc.stream.firstWhere((s) => s is ProfilUcitan);
    });

    test('snimak koji je vec tu dolazi bez osvezavanja (npr. iz lokalne baze), i kada osvezavanje ne uspe', () async {
      final izvor = RucniIzvor()
        ..poslednji = SnimakPregleda(podaci, osvezeno: sat.sada())
        ..greskaOsvezavanja = const GreskaRepozitorijuma('x', vrsta: VrstaKvara.nemaVeze);
      final bloc = ponudeNad(izvor, baza)..add(const PonudeZatrazene());
      addTearDown(bloc.close);
      await sacekaj();
      await sacekaj();

      expect(bloc.state, isA<PonudeUcitane>());
    });
  });

  group('jedan izvor za oba ekrana', () {
    test('osvezavanje sa Pocetne donosi nove podatke i Profilu, bez ijednog dogadjaja Profilu', () async {
      final b = TestBaza(
        student: student,
        ponude: [ponuda()],
        prijave: [prijava(stanje: Poslata(kada: sat.sada()))],
      );
      final izvor = izvorNad(b);
      final ponude = ponudeNad(izvor, b)..add(const PonudeKorisnikPromenjen(andrej));
      final profil = profilNad(izvor, b)..add(const ProfilZatrazen());
      addTearDown(ponude.close);
      addTearDown(profil.close);
      await profil.stream.firstWhere((s) => s is ProfilUcitan);

      b.postavi(prijava(stanje: Povucena(kada: sat.sada())));
      ponude.add(const PonudeOsvezene());

      await profil.stream.firstWhere((s) => s is ProfilUcitan && s.podaci.mojePrijave.single.stanje is Povucena);
    });

    test('tajmer osvezava sam: kada veze nema, kvar stize u snimku, a kada se vrati, nestaje', () async {
      final b = TestBaza(student: student, ponude: [ponuda()]);
      final bloc = ponudeNad(izvorNad(b), b, osveziNa: const Duration(milliseconds: 10))..add(const PonudeZatrazene());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s is PonudeUcitane);

      b.greskaSledecegZahteva = true;
      final vanMreze = await bloc.stream.firstWhere((s) => s is PonudeUcitane && !s.snimak.naMrezi);
      expect((vanMreze as PonudeUcitane).podaci.ponude, hasLength(1));

      await bloc.stream.firstWhere((s) => s is PonudeUcitane && s.snimak.naMrezi);
    });

    test('bez osveziNa nema tajmera', () async {
      final b = TestBaza(student: student, ponude: [ponuda()]);
      final bloc = ponudeNad(izvorNad(b), b)..add(const PonudeZatrazene());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere((s) => s is PonudeUcitane);
      final posle = bloc.state;

      b.greskaSledecegZahteva = true;
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state, same(posle));
    });
  });
}
