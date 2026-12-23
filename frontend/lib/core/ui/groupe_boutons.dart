import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Boutons d’un écran, le principal en dernier. Sur téléphone, ils prennent
/// toute la largeur, le principal en haut.
class GroupeBoutons extends StatelessWidget {
  const GroupeBoutons(this.boutons, {super.key});

  final List<Widget> boutons;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, contraintes) => contraintes.maxWidth < 520
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Espace.xs,
            children: boutons.reversed.toList(),
          )
        : Wrap(spacing: Espace.s, runSpacing: Espace.s, children: boutons),
  );
}
