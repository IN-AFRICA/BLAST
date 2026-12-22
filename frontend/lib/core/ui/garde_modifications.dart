import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'confirmer.dart';

/// Demande confirmation avant de quitter un formulaire modifié.
class GardeModifications extends StatefulWidget {
  const GardeModifications({
    super.key,
    required this.modifie,
    required this.enCours,
    required this.child,
  });

  final bool modifie;

  /// Enregistrement en cours : on ne quitte pas l’écran.
  final bool enCours;
  final Widget child;

  @override
  State<GardeModifications> createState() => _GardeModificationsState();
}

class _GardeModificationsState extends State<GardeModifications> {
  bool _abandonne = false;

  Future<void> _quitter() async {
    final l10n = AppLocalizations.of(context);
    final oui = await confirmer(
      context,
      titre: l10n.abandonnerTitre,
      message: l10n.abandonnerMessage,
      action: l10n.abandonner,
      danger: true,
    );
    if (!oui || !mounted) return;
    setState(() => _abandonne = true);
    // PopScope doit d’abord se reconstruire pour autoriser le retour.
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _abandonne || (!widget.modifie && !widget.enCours),
    onPopInvokedWithResult: (sorti, _) {
      if (!sorti && !widget.enCours) _quitter();
    },
    child: widget.child,
  );
}
