import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podsetnik_za_rok/podsetnik_za_rok.dart';
import 'package:podsetnik_za_rok/src/podsetnik_api.g.dart';

const kanal = 'dev.flutter.pigeon.podsetnik_za_rok.PodsetnikApi.zakazi';

List<PorukaPodsetnika> odgovoriNaKanalu(OdgovorPlatforme odgovor) {
  final poruke = <PorukaPodsetnika>[];
  const codec = PodsetnikApi.pigeonChannelCodec;
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(kanal, (poruka) async {
    final argumenti = codec.decodeMessage(poruka)! as List<Object?>;
    poruke.add(argumenti.single! as PorukaPodsetnika);
    return codec.encodeMessage([odgovor]);
  });
  addTearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(kanal, null),
  );
  return poruke;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final podsetnik = Podsetnik(
    id: 'rok-po-8',
    naslov: 'Rok za prijavu: Upsala',
    tekst: 'Prijave za Uppsala universitet primaju se do 17. 3. u 23:59.',
    kada: DateTime.utc(2027, 3, 16, 22, 59),
  );

  test('zahtev prelazi kanal sa svim poljima, a odgovor Kotlin-a se vraca', () async {
    final poruke = odgovoriNaKanalu(OdgovorPlatforme.zakazan);

    expect(await KanalZakazivac().zakazi(podsetnik), IshodZakazivanja.zakazan);
    final poslata = poruke.single;
    expect(
      (poslata.id, poslata.naslov, poslata.tekst, poslata.kadaMs),
      ('rok-po-8', podsetnik.naslov, podsetnik.tekst, podsetnik.kada.millisecondsSinceEpoch),
    );
  });

  test('odbijena dozvola za obavestenja se javlja kao dozvolaOdbijena', () async {
    odgovoriNaKanalu(OdgovorPlatforme.dozvolaOdbijena);

    expect(await KanalZakazivac().zakazi(podsetnik), IshodZakazivanja.dozvolaOdbijena);
  });

  test('uredjaj bez obavestenja se javlja kao nijePodrzano', () async {
    odgovoriNaKanalu(OdgovorPlatforme.nijePodrzano);

    expect(await KanalZakazivac().zakazi(podsetnik), IshodZakazivanja.nijePodrzano);
  });

  test('platforma bez implementacije registruje Dart klasu koja odgovara nepoznato', () async {
    NepoznatZakazivac.registerWith();
    addTearDown(() => PodsetnikPlatforma.instance = KanalZakazivac());

    expect(await PodsetnikPlatforma.instance.zakazi(podsetnik), IshodZakazivanja.nepoznato);
  });

  test('kanal bez prijemnika baca izuzetak, umesto da odgovara umesto platforme', () async {
    await expectLater(KanalZakazivac().zakazi(podsetnik), throwsA(isA<PlatformException>()));
  });
}
