import 'package:flutter/material.dart';

import '../../core/navigation/section.dart';
import '../../core/ui/etat_vide.dart';
import '../../l10n/app_localizations.dart';

class SegmentsPage extends StatelessWidget {
  const SegmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.segments)),
      body: EtatVide(
        icone: Section.segments.icone,
        titre: l10n.segmentsVideTitre,
        message: l10n.segmentsVideMessage,
      ),
    );
  }
}
