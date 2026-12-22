import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/brand_colors.dart';
import '../theme/tokens.dart';

/// Barre fixe en bas d’un éditeur : un message d’état et « Enregistrer ».
class BarreEnregistrer extends StatelessWidget {
  const BarreEnregistrer({
    super.key,
    required this.message,
    required this.alerte,
    required this.onEnregistrer,
  });

  final String message;

  /// Le message signale un problème.
  final bool alerte;
  final VoidCallback? onEnregistrer;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: BrandColors.encreTrait)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Espace.m,
          vertical: Espace.s,
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Largeur.large),
            child: Row(
              spacing: Espace.m,
              children: [
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      message,
                      style: Theme.of(context).textTheme.titleSmall!
                          .copyWith(color: alerte ? BrandColors.cuivre : null),
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: onEnregistrer,
                  child: Text(AppLocalizations.of(context).enregistrer),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
