import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

class OdbijeneOperacije extends StatelessWidget {
  const OdbijeneOperacije({super.key});

  static String opis(OdbijenaOperacija odbijena, PregledPodataka podaci) {
    final idPonude = switch (odbijena.operacija) {
      NoviNacrt(:final idPonude) => idPonude,
      _ => podaci.prijava(odbijena.operacija.idPrijave)?.idPonude,
    };
    final ponuda = idPonude == null ? null : podaci.ponuda(idPonude);
    final gde = ponuda == null ? '' : ' (${podaci.univerzitet(ponuda.idUniverziteta).grad})';
    final sta = switch (odbijena.operacija) {
      PovlacenjePrijave() => 'Povlačenje prijave$gde nije prihvaćeno.',
      NoviNacrt() || IzmenaNacrta() => 'Nacrt prijave$gde nije sačuvan.',
    };
    return '$sta ${odbijena.razlog?.poruka ?? 'Server nije prihvatio zahtev.'}';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PonudeBloc, PonudeStanje>(
      buildWhen: (pre, sada) => _odbijene(pre) != _odbijene(sada),
      builder: (context, stanje) {
        if (stanje is! PonudeUcitane || stanje.snimak.odbijene.isEmpty) return const SizedBox.shrink();
        final tekst = Theme.of(context).textTheme;
        return Material(
          color: Boje.napomenaPozadina,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final odbijena in stanje.snimak.odbijene)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, size: 20, color: Boje.opasnost),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Text(opis(odbijena, stanje.podaci), style: tekst.bodyMedium),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.read<ProfilBloc>().add(OdbijanjePotvrdjeno(odbijena.kljuc)),
                        child: const Text('U redu'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  static List<OdbijenaOperacija> _odbijene(PonudeStanje stanje) => switch (stanje) {
    PonudeUcitane(:final snimak) => snimak.odbijene,
    _ => const [],
  };
}