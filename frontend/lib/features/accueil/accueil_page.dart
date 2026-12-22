import 'package:flutter/material.dart';

import '../../core/brand/blast_logo.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';

/// Écran provisoire, en attendant le tableau de bord.
class AccueilPage extends StatelessWidget {
  const AccueilPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.accueil)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(Espace.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BlastLogo(hauteur: 72),
              const SizedBox(height: Espace.l),
              Text(
                l10n.accueilSlogan,
                style: Theme.of(context).textTheme.bodyLarge!
                    .copyWith(color: BrandColors.encreDouce),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
