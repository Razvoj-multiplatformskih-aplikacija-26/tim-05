import 'package:flutter/material.dart';

import '../tekst/format.dart';
import '../tekst/poruke_kvara.dart';
import '../tema/tema.dart';


class OznakaVeze extends StatelessWidget {
  const OznakaVeze({super.key, required this.kvar, required this.poslednjaVeza, this.onPonovo});

  final Object? kvar;

  final DateTime poslednjaVeza;

  final VoidCallback? onPonovo;

  static String tekstNaMrezi(DateTime poslednjaVeza) => 'Na mreži · osveženo ${formatVreme(poslednjaVeza)}';

  static String tekstVanMreze(Object kvar, DateTime poslednjaVeza) =>
      '${porukaKvara(kvar)} Prikazani su podaci od ${formatVreme(poslednjaVeza)}.';

  @override
  Widget build(BuildContext context) {
    final tekst = Theme.of(context).textTheme;
    final kvar = this.kvar;
    if (kvar == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Semantics(
          liveRegion: true,
          child: Row(
            children: [
              const Icon(Icons.circle, size: 10, color: Boje.uspeh),
              const SizedBox(width: 8),
              Text(tekstNaMrezi(poslednjaVeza), style: tekst.bodySmall?.copyWith(color: Boje.sporedniTekst)),
            ],
          ),
        ),
      );
    }
    return Material(
      color: Boje.greskaPozadina,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            const Icon(Icons.cloud_off_outlined, size: 20, color: Boje.greska),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(tekstVanMreze(kvar, poslednjaVeza), style: tekst.bodyMedium?.copyWith(color: Boje.tekst)),
              ),
            ),
            if (onPonovo case final ponovo?) TextButton(onPressed: ponovo, child: const Text('Pokušaj ponovo')),
          ],
        ),
      ),
    );
  }
}