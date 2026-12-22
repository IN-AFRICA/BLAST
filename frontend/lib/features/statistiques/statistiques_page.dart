import 'package:flutter/material.dart';

import '../../core/navigation/section.dart';
import '../../core/ui/etat_vide.dart';
import '../../l10n/app_localizations.dart';

class StatistiquesPage extends StatelessWidget {
  const StatistiquesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.statistiques)),
      body: EtatVide(
        icone: Section.statistiques.icone,
        titre: l10n.statistiquesVideTitre,
        message: l10n.statistiquesVideMessage,
      ),
    );
  }
}
