import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/bouton_styles.dart';

/// Demande confirmation avant une action qui compte, comme ConfirmDialog sur le
/// site : lancer une campagne, supprimer des contacts. Renvoie vrai si la
/// personne confirme ; Annuler, Échap ou un appui à côté renvoient faux.
///
/// `danger` met le bouton d’action en cuivre (suppression, envoi définitif).
Future<bool> confirmer(
  BuildContext context, {
  required String titre,
  String? message,
  required String action,
  bool danger = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final reponse = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titre),
      content: message == null
          ? null
          : ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Text(message),
            ),
      actions: [
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.annuler),
        ),
        FilledButton(
          style: danger ? BoutonStyles.danger : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(action),
        ),
      ],
    ),
  );
  return reponse ?? false;
}
