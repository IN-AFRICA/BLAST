import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/brand/brand_mark.dart';
import '../../core/routing/router.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';

/// Écran provisoire, en attendant l’authentification et le tableau de bord.
class AccueilPage extends StatelessWidget {
  const AccueilPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        shape: const Border(),
        actions: [
          IconButton(
            tooltip: l10n.parametres,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(Routes.parametres),
          ),
          const SizedBox(width: Espace.xs),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(Espace.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandMark(size: 72, semanticLabel: 'IN AFRICA'),
              const SizedBox(height: Espace.l),
              Text(l10n.appTitle, style: text.displaySmall),
              const SizedBox(height: Espace.xs),
              Text(
                l10n.accueilSlogan,
                style: text.bodyLarge!.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
