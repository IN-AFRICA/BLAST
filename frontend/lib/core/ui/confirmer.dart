import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/bouton_styles.dart';
import '../theme/tokens.dart';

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
      actionsOverflowButtonSpacing: Espace.xs,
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

/// Demande confirmation, supprime, puis annonce le résultat. `apres` n’est
/// appelé qu’en cas de succès, pour rafraîchir et quitter l’écran.
Future<void> supprimerAvecAccord(
  BuildContext context, {
  required String titre,
  required String message,
  required Future<void> Function() supprimer,
  required String succes,
  required VoidCallback apres,
}) async {
  final l10n = AppLocalizations.of(context);
  final messages = ScaffoldMessenger.of(context);
  final oui = await confirmer(
    context,
    titre: titre,
    message: message,
    action: l10n.supprimer,
    danger: true,
  );
  if (!oui || !context.mounted) return;
  try {
    await supprimer();
  } on Exception {
    messages.showSnackBar(SnackBar(content: Text(l10n.operationImpossible)));
    return;
  }
  if (!context.mounted) return;
  apres();
  messages.showSnackBar(SnackBar(content: Text(succes)));
}
