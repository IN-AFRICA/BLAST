import 'package:flutter/material.dart';

import '../../core/navigation/section.dart';
import '../../core/ui/etat_vide.dart';
import '../../l10n/app_localizations.dart';

class ModelesPage extends StatelessWidget {
  const ModelesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.modeles)),
      body: EtatVide(
        icone: Section.modeles.icone,
        titre: l10n.modelesVideTitre,
        message: l10n.modelesVideMessage,
      ),
    );
  }
}
