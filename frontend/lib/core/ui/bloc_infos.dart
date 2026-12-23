import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/brand_colors.dart';
import '../theme/tokens.dart';

/// Carte avec un titre.
class CarteTitree extends StatelessWidget {
  const CarteTitree({super.key, required this.titre, required this.child});

  final String titre;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Espace.s),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(Espace.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Espace.xs,
          children: [
            Text(titre, style: Theme.of(context).textTheme.titleLarge),
            child,
          ],
        ),
      ),
    ),
  );
}

/// Carte titrée d’informations : le libellé à gauche, la valeur à droite, un
/// trait entre les lignes.
class BlocInfos extends StatelessWidget {
  const BlocInfos(this.titre, this.lignes, {super.key});

  final String titre;
  final List<(String, String)> lignes;

  /// Au-delà, la valeur passe sous son libellé.
  static const _longueurMax = 28;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodySmall!;

    Widget ligne(String libelle, String valeur) {
      final nom = Text(libelle, style: style);
      final longue = valeur.length > _longueurMax;
      final contenu = Text(
        valeur.isEmpty ? l10n.nonRenseigne : valeur,
        textAlign: longue ? TextAlign.start : TextAlign.end,
        style: style.copyWith(
          color: valeur.isEmpty ? BrandColors.encreIndice : BrandColors.encre,
          fontWeight: valeur.isEmpty || longue ? null : FontWeight.w500,
        ),
      );
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: longue
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Espace.xxs,
                children: [nom, contenu],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Espace.m,
                children: [
                  nom,
                  Expanded(child: contenu),
                ],
              ),
      );
    }

    return CarteTitree(
      titre: titre,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (libelle, valeur)) in lignes.indexed) ...[
            if (i > 0) const Divider(),
            ligne(libelle, valeur),
          ],
        ],
      ),
    );
  }
}
