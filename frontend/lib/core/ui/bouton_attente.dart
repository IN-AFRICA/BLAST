import 'package:flutter/material.dart';

import '../theme/brand_colors.dart';
import '../theme/tokens.dart';

/// Bouton plein qui montre l’attente sans changer de taille ni de couleur.
class BoutonAttente extends StatelessWidget {
  const BoutonAttente({
    super.key,
    required this.enCours,
    required this.onPressed,
    required this.libelle,
    required this.libelleAttente,
    this.style,
  });

  final bool enCours;
  final VoidCallback onPressed;
  final String libelle;

  /// Annoncé par le lecteur d’écran.
  final String libelleAttente;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: style,
    onPressed: enCours ? () {} : onPressed,
    child: Stack(
      alignment: Alignment.center,
      children: [
        AnimatedOpacity(
          opacity: enCours ? 0 : 1,
          duration: Mouvement.rapide,
          child: Text(libelle),
        ),
        if (enCours)
          SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: BrandColors.blanc,
              backgroundColor: BrandColors.blanc.withValues(alpha: 0.25),
              semanticsLabel: libelleAttente,
            ),
          ),
      ],
    ),
  );
}
