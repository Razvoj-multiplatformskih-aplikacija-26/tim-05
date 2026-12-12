import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';

void main() {
  final sada = DateTime(2026, 12, 12);

  test('sukob sa odbijanjem: poruka kaže da je prijava odbijena i navodi razlog koordinatora', () {
    final greska = NedozvoljenPrelaz(
      iz: Odbijena(odlucio: const IdKorisnika('k-polimi'), kada: sada, razlog: 'Popunjena mesta.'),
      u: Povucena(kada: sada),
    );

    expect(greska.poruka, 'Promena nije moguća: prijava je u međuvremenu odbijena. Razlog: Popunjena mesta.');
  });

  test('sukob sa drugim stanjem: poruka kaže koje je stanje važilo', () {
    final greska = NedozvoljenPrelaz(
      iz: Povucena(kada: sada),
      u: Prihvacena(odlucio: const IdKorisnika('k'), kada: sada),
    );

    expect(greska.poruka, 'Promena nije moguća: prijava je u međuvremenu promenjena i sada je „Povučena".');
  });
}