import 'package:flutter/material.dart';

import '../../core/navigation/section.dart';
import '../../core/ui/etat_vide.dart';
import '../../l10n/app_localizations.dart';

class AdministrationPage extends StatelessWidget {
  const AdministrationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.administration)),
      body: EtatVide(
        icone: Section.administration.icone,
        titre: l10n.administrationVideTitre,
        message: l10n.administrationVideMessage,
      ),
    );
  }
}
