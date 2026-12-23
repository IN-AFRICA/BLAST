import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/squelette.dart';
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
  const TuilesBilan(this.bilan, {super.key, this.essentiel = false});

  final Bilan bilan;

  /// Sans les plaintes ni les ouvertures.
  final bool essentiel;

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
      if (!essentiel) ...[
        (l10n.statPlaintes, bilan.plaintes, part(bilan.tauxDe(bilan.plaintes))),
        (l10n.statOuvertures, bilan.ouverts, l10n.indicatif),
      ],
    ];

    return _Grille(
      essentiel: essentiel,
      children: [
        for (final (libelle, valeur, detail) in tuiles)
          _Tuile(libelle, nombre(context, valeur), detail),
      ],
    );
  }
}

/// À la place de TuilesBilan pendant le chargement.
class SqueletteTuiles extends StatelessWidget {
  const SqueletteTuiles({super.key, this.essentiel = false});

  final bool essentiel;

  @override
  Widget build(BuildContext context) => _Grille(
    essentiel: essentiel,
    children: [
      for (var i = 0; i < (essentiel ? 4 : 6); i++)
        const Card(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Espace.m,
              vertical: Espace.m,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Espace.xs,
              children: [
                Bloc(largeur: 64, hauteur: 12),
                Bloc(largeur: 88, hauteur: 24),
                Bloc(largeur: 104, hauteur: 12),
              ],
            ),
          ),
        ),
    ],
  );
}

class _Grille extends StatelessWidget {
  const _Grille({required this.essentiel, required this.children});

  final bool essentiel;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, contraintes) {
      final colonnes = contraintes.maxWidth < Largeur.tablette
          ? 2
          : essentiel
          ? 4
          : 3;
      final largeur =
          (contraintes.maxWidth - Espace.s * (colonnes - 1)) / colonnes;
      return Wrap(
        spacing: Espace.s,
        runSpacing: Espace.s,
        children: [
          for (final tuile in children)
            // Arrondi vers le bas, pour rester sur la ligne.
            SizedBox(width: largeur.floorToDouble(), child: tuile),
        ],
      );
    },
  );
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
          padding: const EdgeInsets.symmetric(
            horizontal: Espace.m,
            vertical: Espace.s,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                libelle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall,
              ),
              Text(
                valeur,
                style: text.headlineSmall!.copyWith(color: BrandColors.encre),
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
