import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

void main() {
  test('bez veze: poruka kaže i zašto radnja radi samo uz mrežu', () {
    const bezVeze = GreskaRepozitorijuma('Connection refused', vrsta: VrstaKvara.nemaVeze);

    expect(
      porukaKvaraSamoUzMrezu(bezVeze, SamoUzMrezu.potvrdaMesta),
      'Nema veze sa serverom. Potvrda mesta radi samo uz mrežu, jer o mestima odlučuje server.',
    );
  });

  test('bez veze: izmena poslate prijave kaze zašto radi samo uz mrezu', () {
    const bezVeze = GreskaRepozitorijuma('Connection refused', vrsta: VrstaKvara.nemaVeze);

    expect(
      porukaKvaraSamoUzMrezu(bezVeze, SamoUzMrezu.izmenaPoslatePrijave),
      'Nema veze sa serverom. Izmena poslate prijave radi samo uz mrežu, '
      'jer o poslatoj prijavi koordinator možda već odlučuje.',
    );
  });


  test('druga greška (server): samo poruka o grešci, bez objašnjenja o mreži', () {
    const server = GreskaRepozitorijuma('500', vrsta: VrstaKvara.greskaServera);

    expect(porukaKvaraSamoUzMrezu(server, SamoUzMrezu.potvrdaMesta), 'Greška na serveru.');
  });
}