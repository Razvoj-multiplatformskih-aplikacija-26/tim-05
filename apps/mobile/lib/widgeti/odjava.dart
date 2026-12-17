import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract final class OdjavaBezVeze {
  static const naslov = 'Odjaviti se bez veze sa serverom?';
  static const naslovNeposlate = 'Odjaviti se pre slanja izmena?';
  static const tekst =
      'Prijava na nalog traži vezu sa serverom: dok se veza ne vrati, na ovom telefonu niko ne može da se '
      'prijavi. Odjava briše vaše prijave i profil sačuvane na ovom telefonu; ponude ostaju.';
  static const tekstNaMrezi = 'Odjava briše vaše prijave i profil sačuvane na ovom telefonu; ponude ostaju.';
  static const ostani = 'Ostani prijavljen';
  static const odjavi = 'Odjavi se';

  static String neposlate(int broj, String korisnickoIme) =>
      'Neposlate izmene: $broj. Ostaju na ovom telefonu i šalju se kada se ponovo prijavite kao $korisnickoIme; '
      'ne šalju se u ime drugog korisnika.';
}

Future<void> odjaviSe(BuildContext context, ProfilSaPodacima stanje) async {
  final bezVeze = !stanje.snimak.naMrezi;
  final neposlate = stanje.snimak.cekaSlanje.length;
  if (bezVeze || neposlate > 0) {
    final korisnickoIme = switch (context.read<SesijaBloc>().state) {
      Prijavljen(:final korisnik) => korisnik.korisnickoIme,
      _ => '',
    };
    final potvrdjeno = await showDialog<bool>(
      context: context,
      builder: (dijalog) => AlertDialog(
        title: Text(bezVeze ? OdjavaBezVeze.naslov : OdjavaBezVeze.naslovNeposlate),
        content: Text(
          [
            bezVeze ? OdjavaBezVeze.tekst : OdjavaBezVeze.tekstNaMrezi,
            if (neposlate > 0) OdjavaBezVeze.neposlate(neposlate, korisnickoIme),
          ].join(' '),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dijalog, false), child: const Text(OdjavaBezVeze.ostani)),
          FilledButton(onPressed: () => Navigator.pop(dijalog, true), child: const Text(OdjavaBezVeze.odjavi)),
        ],
      ),
    );
    if (potvrdjeno != true || !context.mounted) return;
  }
  context.read<SesijaBloc>().add(const OdjavaZatrazena());
}