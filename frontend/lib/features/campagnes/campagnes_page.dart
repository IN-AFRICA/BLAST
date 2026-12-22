import 'package:flutter/material.dart';

import '../../core/navigation/section.dart';
import '../../core/ui/etat_vide.dart';
import '../../l10n/app_localizations.dart';

class CampagnesPage extends StatelessWidget {
  const CampagnesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.campagnes)),
      body: EtatVide(
        icone: Section.campagnes.icone,
        titre: l10n.campagnesVideTitre,
        message: l10n.campagnesVideMessage,
      ),
    );
  }
}
