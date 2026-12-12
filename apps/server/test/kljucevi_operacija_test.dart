@Tags(['db'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:api_contract/api_contract.dart';
import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart';
import 'package:relic/relic.dart' show IOAdapter, RelicServer;
import 'package:server/server.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

const imeBaze = 'erasmus_test_kljucevi';

late Pool<void> baza;
late RelicServer server;
late Uri adresa;
late String demoLozinka;

Uri putanja(String p) => adresa.replace(path: p);

Future<String> tokenZa(String korisnickoIme) async {
  final odgovor = await http.post(
    putanja(ApiPutanje.sesije),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(PrijavljivanjeDto(korisnickoIme: korisnickoIme, lozinka: demoLozinka).toJson()),
  );
  return SesijaDto.fromJson(jsonDecode(odgovor.body) as Map<String, Object?>).token!;
}

Map<String, String> kao(String token, {String? kljuc}) => {
  'Authorization': 'Bearer $token',
  'Content-Type': 'application/json',
  ApiZaglavlja.kljucOperacije: ?kljuc,
};

Future<http.Response> post(String token, String p, Map<String, Object?>? telo, {String? kljuc}) => http.post(
  putanja(p),
  headers: kao(token, kljuc: kljuc),
  body: telo == null ? null : jsonEncode(telo),
);

String kodIz(http.Response odgovor) => (jsonDecode(odgovor.body) as Map<String, Object?>)['code']! as String;

Future<int> broj(String sql, [Map<String, Object?>? parametri]) async =>
    (await baza.execute(Sql.named(sql), parameters: parametri)).single[0]! as int;

Future<void> migrirajDbmate(Uri adresaBaze) async {
  final uCompose = adresaBaze.replace(host: 'db', port: 5432, path: '/$imeBaze');
  final rezultat = await Process.run('docker', [
    'compose',
    'run',
    '--rm',
    '-e',
    'DATABASE_URL=$uCompose',
    'migrate',
  ], workingDirectory: '../..');
  if (rezultat.exitCode != 0) throw StateError('dbmate nije uspeo: ${rezultat.stderr}');
}

const nacrtZaUppsalu = {'offerId': 'po-8', 'letter': 'Uppsala me zanima zbog programa računarstva.', 'submit': false};

void main() {
  setUpAll(() async {
    final konfiguracija = KonfiguracijaServera.izOkruzenja(serverEnvironment());
    demoLozinka = konfiguracija.demoLozinka!;
    final admin = Pool<void>.withUrl(konfiguracija.adresaBaze);
    await admin.execute('DROP DATABASE IF EXISTS $imeBaze WITH (FORCE)');
    await admin.execute('CREATE DATABASE $imeBaze');
    await admin.close();
    baza = Pool<void>.withUrl(Uri.parse(konfiguracija.adresaBaze).replace(path: '/$imeBaze').toString());
    await migrirajDbmate(Uri.parse(konfiguracija.adresaBaze));
    final sesije = RukovaociSesija(
      nalozi: SkladisteNaloga(baza),
      tajna: konfiguracija.tajnaZaTokene,
      trajanje: const Duration(hours: 1),
    );
    final erasmus = RukovaociErasmusa(skladiste: PostgresErasmus(baza), sat: const SistemskiSat());
    server = RelicServer(() => IOAdapter.bind(InternetAddress.loopbackIPv4, port: 0));
    await server.mountAndStart(
      napraviHandler(
        sesije,
        erasmus: erasmus,
        kljucevi: KljuceviOperacija(baza, sat: const SistemskiSat()),
        dozvoljenaPorekla: const [],
      ),
    );
    adresa = Uri.parse('http://localhost:${server.port}');
  });

  setUp(() async {
    await baza.execute(
      'TRUNCATE sacuvane_ponude, prijave, znanje_jezika, studenti, ponude, korisnici, univerziteti CASCADE',
    );
    await upisiPocetnePodatke(baza, sada: DateTime.now(), demoLozinka: demoLozinka);
  });

  tearDownAll(() async {
    await server.close();
    await baza.close();
  });

  test('ista nova prijava poslata dvaput sa istim ključem: isti odgovor i jedan zapis u bazi', () async {
    final andrej = await tokenZa('student1');
    final pre = await broj("SELECT count(*)::int FROM prijave WHERE id_studenta = 's-1'");

    final prvi = await post(andrej, ApiPutanje.prijave, nacrtZaUppsalu, kljuc: 'nova-1');
    final ponovljen = await post(andrej, ApiPutanje.prijave, nacrtZaUppsalu, kljuc: 'nova-1');

    expect([prvi.statusCode, ponovljen.statusCode], [201, 201]);
    expect(ponovljen.body, prvi.body);
    expect(prvi.headers[ApiZaglavlja.ponovljenOdgovor.toLowerCase()], isNull);
    expect(ponovljen.headers[ApiZaglavlja.ponovljenOdgovor.toLowerCase()], 'true');
    expect(await broj("SELECT count(*)::int FROM prijave WHERE id_studenta = 's-1'"), pre + 1);
  });

  test('bez ključa ponovljena nova prijava nailazi na pravilo: klijent ne bi znao da je prva uspela', () async {
    final andrej = await tokenZa('student1');

    final prvi = await post(andrej, ApiPutanje.prijave, nacrtZaUppsalu);
    final ponovljen = await post(andrej, ApiPutanje.prijave, nacrtZaUppsalu);

    expect([prvi.statusCode, ponovljen.statusCode], [201, 409]);
    expect(kodIz(ponovljen), KodoviGresaka.vecPostojiPrijava);
  });

  test('povlačenje ponovljeno sa istim ključem: isti odgovor, prijava povučena jednom', () async {
    final andrej = await tokenZa('student1');

    final prvi = await post(andrej, ApiPutanje.povlacenje('p-2'), null, kljuc: 'povuci-p-2');
    final ponovljen = await post(andrej, ApiPutanje.povlacenje('p-2'), null, kljuc: 'povuci-p-2');

    expect([prvi.statusCode, ponovljen.statusCode], [200, 200]);
    expect(ponovljen.body, prvi.body);
    expect(ponovljen.headers[ApiZaglavlja.ponovljenOdgovor.toLowerCase()], 'true');
    expect(await broj("SELECT count(*)::int FROM prijave WHERE id = 'p-2' AND stanje = 'povucena'"), 1);
  });

  test('isti ključ za drugi zahtev: 422 idempotency-key-reused i ništa se ne izvršava', () async {
    final andrej = await tokenZa('student1');
    await post(andrej, ApiPutanje.prijave, nacrtZaUppsalu, kljuc: 'k-1');
    final pre = await broj("SELECT count(*)::int FROM prijave WHERE stanje = 'povucena'");

    final drugaRuta = await post(andrej, ApiPutanje.povlacenje('p-2'), null, kljuc: 'k-1');
    final drugoTelo = await post(andrej, ApiPutanje.prijave, {
      ...nacrtZaUppsalu,
      'letter': 'Drugo pismo.',
    }, kljuc: 'k-1');

    expect([drugaRuta.statusCode, drugoTelo.statusCode], [422, 422]);
    expect([kodIz(drugaRuta), kodIz(drugoTelo)], everyElement(KodoviGresaka.kljucZaDrugiZahtev));
    expect(await broj("SELECT count(*)::int FROM prijave WHERE stanje = 'povucena'"), pre);
  });

  test('ključ u obradi daje 409 idempotency-key-in-use; napušten ključ (posle 60 s) se izvršava ponovo', () async {
    final andrej = await tokenZa('student1');
    final izmena = {'letter': 'Dopunjeno pismo za Lisabon.', 'submit': false};
    final prvi = await post(andrej, ApiPutanje.izmena('p-1'), izmena, kljuc: 'izmena-p-1');
    final kljuc = {'kljuc': 'izmena-p-1'};

    await baza.execute(
      Sql.named('UPDATE kljucevi_operacija SET status = NULL, telo = NULL WHERE kljuc = @kljuc'),
      parameters: kljuc,
    );
    final uObradi = await post(andrej, ApiPutanje.izmena('p-1'), izmena, kljuc: 'izmena-p-1');
    await baza.execute(
      Sql.named("UPDATE kljucevi_operacija SET napravljen = now() - interval '2 minutes' WHERE kljuc = @kljuc"),
      parameters: kljuc,
    );
    final napusten = await post(andrej, ApiPutanje.izmena('p-1'), izmena, kljuc: 'izmena-p-1');

    expect([prvi.statusCode, uObradi.statusCode, napusten.statusCode], [200, 409, 200]);
    expect(kodIz(uObradi), KodoviGresaka.kljucUObradi);
    expect(napusten.headers[ApiZaglavlja.ponovljenOdgovor.toLowerCase()], isNull);
  });

  test('ključ pripada korisniku: isti tekst ključa kod drugog studenta je nova operacija', () async {
    await post(await tokenZa('student1'), ApiPutanje.prijave, nacrtZaUppsalu, kljuc: 'isti-tekst');

    final marko = await post(await tokenZa('student2'), ApiPutanje.prijave, nacrtZaUppsalu, kljuc: 'isti-tekst');

    expect(marko.statusCode, 201);
    expect(marko.headers[ApiZaglavlja.ponovljenOdgovor.toLowerCase()], isNull);
    expect((jsonDecode(marko.body) as Map<String, Object?>)['studentId'], 's-2');
  });

  test('ključ starije od 24 h se briše, pa se isti ključ ponovo izvršava', () async {
    final andrej = await tokenZa('student1');
    final izmena = {'letter': 'Dopunjeno pismo za Lisabon.', 'submit': false};
    await post(andrej, ApiPutanje.izmena('p-1'), izmena, kljuc: 'star');
    await baza.execute("UPDATE kljucevi_operacija SET napravljen = now() - interval '25 hours'");

    final posleIsteka = await post(andrej, ApiPutanje.izmena('p-1'), izmena, kljuc: 'star');

    expect(posleIsteka.statusCode, 200);
    expect(posleIsteka.headers[ApiZaglavlja.ponovljenOdgovor.toLowerCase()], isNull);
    expect(await broj('SELECT count(*)::int FROM kljucevi_operacija'), 1);
  });

  test('ključ duži od 255 znakova: 400', () async {
    final odgovor = await post(await tokenZa('student1'), ApiPutanje.prijave, nacrtZaUppsalu, kljuc: 'k' * 256);

    expect(odgovor.statusCode, 400);
    expect(kodIz(odgovor), KodoviGresaka.losZahtev);
  });
}