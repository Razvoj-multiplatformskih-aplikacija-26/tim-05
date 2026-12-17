import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract final class OdjavaBezVeze {
  static const naslov = 'Odjaviti se bez veze sa serverom?';
  static const tekst =
      'Prijava na nalog traži vezu sa serverom: dok se veza ne vrati, na ovom telefonu niko ne može da se '
      'prijavi. Odjava briše vaše prijave i profil sačuvane na ovom telefonu; ponude ostaju.';
  static const ostani = 'Ostani prijavljen';
  static const odjavi = 'Odjavi se';
}

Future<void> odjaviSe(BuildContext context, ProfilSaPodacima stanje) async {
  if (!stanje.snimak.naMrezi) {
    final potvrdjeno = await showDialog<bool>(
      context: context,
      builder: (dijalog) => AlertDialog(
        title: const Text(OdjavaBezVeze.naslov),
        content: const Text(OdjavaBezVeze.tekst),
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