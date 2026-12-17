import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

final class TestSlanje implements SlanjeOperacija {
  TestSlanje({this.odgovor});

  Future<Rezultat<Prijava>> Function(OperacijaPrijave operacija)? odgovor;

  final pokusaji = <(OperacijaPrijave, String)>[];

  @override
  Future<Rezultat<Prijava>> posalji(OperacijaPrijave operacija, {required String kljuc}) async {
    pokusaji.add((operacija, kljuc));
    final odgovor = this.odgovor;
    if (odgovor == null) throw const GreskaRepozitorijuma('Server nije dostupan', vrsta: VrstaKvara.nemaVeze);
    return odgovor(operacija);
  }
}