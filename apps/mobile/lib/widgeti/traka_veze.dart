import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';


class TrakaVeze extends StatelessWidget {
  const TrakaVeze({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PonudeBloc, PonudeStanje>(
      buildWhen: (pre, sada) => _snimak(pre) != _snimak(sada),
      builder: (context, stanje) => switch (_snimak(stanje)) {
        null => const SizedBox.shrink(),
        final snimak => ColoredBox(
          color: Boje.bela,
          child: OznakaVeze(
            kvar: snimak.kvarVeze,
            poslednjaVeza: snimak.osvezeno,
            onPonovo: () => context.read<PonudeBloc>().add(const PonudeOsvezene()),
          ),
        ),
      },
    );
  }

  static SnimakPregleda? _snimak(PonudeStanje stanje) => switch (stanje) {
    PonudeUcitane(:final snimak) => snimak,
    _ => null,
  };
}
