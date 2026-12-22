import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../campagnes/campagne.dart';
import 'tuiles_bilan.dart';

/// Barres horizontales du taux de clic, une par campagne. Une seule mesure,
/// donc une seule couleur, et la valeur est écrite au bout de chaque barre.
class TauxClic extends StatelessWidget {
  const TauxClic(this.campagnes, {super.key});

  final List<Campagne> campagnes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    double taux(Campagne c) => c.bilan.tauxDe(c.bilan.cliques) ?? 0;
    final maximum = campagnes.map(taux).fold(0.0, max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in campagnes)
          Tooltip(
            message: l10n.clicsSurRemis(c.bilan.cliques, c.bilan.remis),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Espace.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Espace.xxs,
                children: [
                  Text(c.nom, style: text.bodySmall),
                  Row(
                    spacing: Espace.xs,
                    children: [
                      Expanded(
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: maximum == 0 ? 0 : taux(c) / maximum,
                          child: const SizedBox(
                            height: 14,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: BrandColors.cobalt,
                                borderRadius: BorderRadius.horizontal(
                                  right: Radius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 64,
                        child: Text(
                          pourcent(context, taux(c)),
                          style: text.titleSmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
