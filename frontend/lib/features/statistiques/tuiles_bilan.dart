import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../campagnes/campagne.dart';

/// « 12,5 % », au plus une décimale.
String pourcent(BuildContext context, double part) {
  final format = NumberFormat.percentPattern(
    Localizations.localeOf(context).toString(),
  )..maximumFractionDigits = 1;
  return format.format(part);
}

String nombre(BuildContext context, int valeur) =>
    NumberFormat.decimalPattern(Localizations.localeOf(context).toString())
        .format(valeur);

/// Chiffres clés d’un bilan : le nombre, puis sa part des messages remis.
class TuilesBilan extends StatelessWidget {
  const TuilesBilan(this.bilan, {super.key});

  final Bilan bilan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String part(double? taux) =>
        taux == null ? '' : l10n.partDesRemis(pourcent(context, taux));

    final tuiles = [
      (l10n.statEnvoyes, bilan.envoyes, l10n.dontRemis(bilan.remis)),
      (l10n.statClics, bilan.cliques, part(bilan.tauxDe(bilan.cliques))),
      (
        l10n.statDesabonnements,
        bilan.desabonnes,
        part(bilan.tauxDe(bilan.desabonnes)),
      ),
      (
        l10n.statRebonds,
        bilan.rebonds,
        bilan.tauxRebond == null
            ? ''
            : l10n.partDesEnvoyes(pourcent(context, bilan.tauxRebond!)),
      ),
      (l10n.statPlaintes, bilan.plaintes, part(bilan.tauxDe(bilan.plaintes))),
      (l10n.statOuvertures, bilan.ouverts, l10n.indicatif),
    ];

    return LayoutBuilder(
      builder: (context, contraintes) {
        final colonnes = contraintes.maxWidth >= Largeur.tablette ? 3 : 2;
        final largeur =
            (contraintes.maxWidth - Espace.s * (colonnes - 1)) / colonnes;
        return Wrap(
          spacing: Espace.s,
          runSpacing: Espace.s,
          children: [
            for (final (libelle, valeur, detail) in tuiles)
              SizedBox(
                // Arrondi vers le bas, pour rester sur la ligne.
                width: largeur.floorToDouble(),
                child: _Tuile(libelle, nombre(context, valeur), detail),
              ),
          ],
        );
      },
    );
  }
}

class _Tuile extends StatelessWidget {
  const _Tuile(this.libelle, this.valeur, this.detail);

  final String libelle;
  final String valeur;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(Espace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                libelle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall,
              ),
              const SizedBox(height: Espace.xxs),
              Text(
                valeur,
                style: text.headlineMedium!.copyWith(color: BrandColors.encre),
              ),
              Text(
                detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
