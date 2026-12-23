import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../campagnes/campagne.dart';
import 'tuiles_bilan.dart';

/// Ce que mesure un graphique, en part des messages remis ou envoyés.
enum Mesure {
  clics,
  ouvertures,
  desabonnements,
  rebonds;

  int nombre(Bilan b) => switch (this) {
    clics => b.cliques,
    ouvertures => b.ouverts,
    desabonnements => b.desabonnes,
    rebonds => b.rebonds,
  };

  int total(Bilan b) => this == rebonds ? b.envoyes : b.remis;

  double taux(Bilan b) => total(b) == 0 ? 0 : nombre(b) / total(b);

  String libelle(AppLocalizations l10n) => switch (this) {
    clics => l10n.statClics,
    ouvertures => l10n.statOuvertures,
    desabonnements => l10n.statDesabonnements,
    rebonds => l10n.statRebonds,
  };
}

/// Barres horizontales d’un taux. Une seule mesure, donc une seule couleur, et
/// la valeur est écrite au bout de chaque barre.
class BarresTaux extends StatelessWidget {
  const BarresTaux({
    super.key,
    required this.lignes,
    this.mesure = Mesure.clics,
  });

  final List<({String nom, Bilan bilan})> lignes;
  final Mesure mesure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final maximum = lignes.map((l) => mesure.taux(l.bilan)).fold(0.0, max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (:nom, :bilan) in lignes)
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Espace.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Espace.xxs,
                children: [
                  Row(
                    spacing: Espace.s,
                    children: [
                      Expanded(
                        child: Text(
                          nom,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall!.copyWith(
                            color: BrandColors.encre,
                          ),
                        ),
                      ),
                      Text(
                        l10n.nombreSur(
                          mesure.nombre(bilan),
                          mesure.total(bilan),
                        ),
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                  Row(
                    spacing: Espace.xs,
                    children: [
                      Expanded(
                        child: AnimatedFractionallySizedBox(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : Mouvement.lent,
                          curve: Mouvement.courbe,
                          alignment: Alignment.centerLeft,
                          widthFactor: maximum == 0
                              ? 0
                              : mesure.taux(bilan) / maximum,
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
                        width: 56,
                        child: Text(
                          pourcent(context, mesure.taux(bilan)),
                          textAlign: TextAlign.end,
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
