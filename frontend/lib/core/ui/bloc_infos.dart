import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/brand_colors.dart';
import '../theme/tokens.dart';

/// Carte titrée d’informations, sous la forme libellé et valeur.
class BlocInfos extends StatelessWidget {
  const BlocInfos(this.titre, this.lignes, {super.key});

  final String titre;
  final List<(String, String)> lignes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: Espace.s),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(Espace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(titre, style: text.titleLarge),
              for (final (libelle, valeur) in lignes) ...[
                const SizedBox(height: Espace.xs),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Espace.m,
                  children: [
                    // Le titre suffit quand la carte n’a que cette valeur.
                    if (libelle != titre)
                      Expanded(
                        flex: 2,
                        child: Text(libelle, style: text.bodySmall),
                      ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        valeur.isEmpty ? l10n.nonRenseigne : valeur,
                        style: text.bodySmall!.copyWith(
                          color: valeur.isEmpty
                              ? BrandColors.encreIndice
                              : BrandColors.encre,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
