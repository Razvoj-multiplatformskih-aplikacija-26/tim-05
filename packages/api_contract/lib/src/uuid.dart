import 'dart:math';

final _uuidV4 = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

String uuidV4(Random slucajno) {
  final bajtovi = [for (var i = 0; i < 16; i++) slucajno.nextInt(256)];
  bajtovi[6] = (bajtovi[6] & 0x0f) | 0x40;
  bajtovi[8] = (bajtovi[8] & 0x3f) | 0x80;
  final hex = [for (final b in bajtovi) b.toRadixString(16).padLeft(2, '0')].join();
  return [
    hex.substring(0, 8),
    hex.substring(8, 12),
    hex.substring(12, 16),
    hex.substring(16, 20),
    hex.substring(20),
  ].join('-');
}

bool jeUuidV4(String tekst) => _uuidV4.hasMatch(tekst);
