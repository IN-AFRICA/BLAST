import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'etat_vide.dart';

/// Chargement échoué, avec un bouton pour réessayer.
class EtatErreur extends StatelessWidget {
  const EtatErreur({super.key, required this.onReessayer});

  final VoidCallback onReessayer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EtatVide(
      icone: Icons.cloud_off_outlined,
      titre: l10n.chargementImpossible,
      message: l10n.chargementImpossibleMessage,
      action: FilledButton.tonal(
        onPressed: onReessayer,
        child: Text(l10n.reessayer),
      ),
    );
  }
}
