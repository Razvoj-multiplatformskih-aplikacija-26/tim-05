import 'package:api_contract/api_contract.dart';
import 'package:hashlib/hashlib.dart';
import 'package:postgres/postgres.dart';
import 'package:relic/relic.dart';
import 'package:use_cases/use_cases.dart';

import 'http.dart';
import 'sesije.dart';

final class KljuceviOperacija {
  KljuceviOperacija(
    this._baza, {
    required this.sat,
    this.cuvaSe = const Duration(hours: 24),
    this.napustenPosle = const Duration(seconds: 60),
  });

  final Session _baza;
  final Sat sat;

  final Duration cuvaSe;

  final Duration napustenPosle;

  Handler jednom(Handler rukovalac) => (Request zahtev) async {
    final kljuc = zahtev.headers[ApiZaglavlja.kljucOperacije]?.firstOrNull;
    if (kljuc == null) return rukovalac(zahtev);
    if (kljuc.isEmpty || kljuc.length > 255) return losZahtev('Idempotency-Key has 1 to 255 characters');
    final telo = await zahtev.readAsString(maxLength: najviseBajtovaTela);
    final otisak = sha256.string('${zahtev.method.value} ${zahtev.url.path}\n$telo').hex();
    final korisnik = trenutnaSesija.get(zahtev).korisnik.id.vrednost;
    final sada = sat.sada().toUtc();
    await _baza.execute(
      Sql.named('DELETE FROM kljucevi_operacija WHERE napravljen < @pre'),
      parameters: {'pre': sada.subtract(cuvaSe)},
    );
    final zauzet = await _baza.execute(
      Sql.named('''
        INSERT INTO kljucevi_operacija AS sacuvan (id_korisnika, kljuc, otisak, napravljen)
        VALUES (@korisnik, @kljuc, @otisak, @sada)
        ON CONFLICT (id_korisnika, kljuc) DO UPDATE SET napravljen = @sada
          WHERE sacuvan.status IS NULL AND sacuvan.otisak = @otisak AND sacuvan.napravljen < @napusten
      '''),
      parameters: {
        'korisnik': korisnik,
        'kljuc': kljuc,
        'otisak': otisak,
        'sada': sada,
        'napusten': sada.subtract(napustenPosle),
      },
    );
    if (zauzet.affectedRows == 0) return _raniji(korisnik, kljuc, otisak);
    try {
      final ponovo = zahtev.copyWith(body: Body.fromString(telo, mimeType: zahtev.mimeType));
      final rezultat = await rukovalac(ponovo);
      if (rezultat is! Response) {
        await _zaboravi(korisnik, kljuc);
        return rezultat;
      }
      final tekst = await rezultat.readAsString();
      if (rezultat.statusCode >= 500) {
        await _zaboravi(korisnik, kljuc);
      } else {
        await _baza.execute(
          Sql.named(
            'UPDATE kljucevi_operacija SET status = @status, tip_sadrzaja = @tip, telo = @telo '
            'WHERE id_korisnika = @korisnik AND kljuc = @kljuc',
          ),
          parameters: {
            'status': rezultat.statusCode,
            'tip': rezultat.mimeType?.toHeaderValue(),
            'telo': tekst,
            'korisnik': korisnik,
            'kljuc': kljuc,
          },
        );
      }
      return rezultat.copyWith(body: Body.fromString(tekst, mimeType: rezultat.mimeType));
    } catch (_) {
      await _zaboravi(korisnik, kljuc);
      rethrow;
    }
  };

  Future<Response> _raniji(String korisnik, String kljuc, String otisak) async {
    final redovi = await _baza.execute(
      Sql.named(
        'SELECT otisak, status, tip_sadrzaja, telo FROM kljucevi_operacija '
        'WHERE id_korisnika = @korisnik AND kljuc = @kljuc',
      ),
      parameters: {'korisnik': korisnik, 'kljuc': kljuc},
    );
    final [sacuvanOtisak, status, tip, telo] = redovi.single;
    if (sacuvanOtisak != otisak) return odgovorSaProblemom(kljucZaDrugiZahtev);
    if (status is! int || telo is! String) return odgovorSaProblemom(kljucUObradi);
    return Response(
      status,
      body: Body.fromString(telo, mimeType: tip is String ? MimeType.parse(tip) : null),
      headers: Headers.build((zaglavlja) => zaglavlja[ApiZaglavlja.ponovljenOdgovor] = ['true']),
    );
  }

  Future<void> _zaboravi(String korisnik, String kljuc) => _baza.execute(
    Sql.named('DELETE FROM kljucevi_operacija WHERE id_korisnika = @korisnik AND kljuc = @kljuc'),
    parameters: {'korisnik': korisnik, 'kljuc': kljuc},
  );
}

const kljucZaDrugiZahtev = ProblemDto(
  status: 422,
  code: KodoviGresaka.kljucZaDrugiZahtev,
  title: 'Idempotency-Key was used for another request',
);

const kljucUObradi = ProblemDto(
  status: 409,
  code: KodoviGresaka.kljucUObradi,
  title: 'A request with this Idempotency-Key is still running',
);