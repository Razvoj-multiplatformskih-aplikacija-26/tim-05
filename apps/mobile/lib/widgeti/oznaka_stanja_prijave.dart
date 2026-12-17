import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui/ui.dart';

class OznakaStanjaPrijave extends StatelessWidget {
  const OznakaStanjaPrijave({super.key, required this.prijava});

  final Prijava prijava;

  @override
  Widget build(BuildContext context) {
    final cekaSlanje = context.select<ProfilBloc, bool>(
      (bloc) => switch (bloc.state) {
        ProfilSaPodacima(:final snimak) => snimak.cekaSlanje.contains(prijava.id),
        _ => false,
      },
    );
    return OznakaStanja(stanje: prijava.stanje, cekaSlanje: cekaSlanje);
  }
}