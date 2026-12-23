import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/ui/filtre_menu.dart';
import '../../core/ui/squelette.dart';
import '../../l10n/app_localizations.dart';
import 'barres_taux.dart';
import 'statistiques_repository.dart';

/// Résultats d’une période selon le lieu, le secteur, la catégorie ou le
/// segment des destinataires.
class Comparaison extends ConsumerStatefulWidget {
  const Comparaison(this.periode, {super.key});

  final Periode periode;

  @override
  ConsumerState<Comparaison> createState() => _ComparaisonState();
}

class _ComparaisonState extends ConsumerState<Comparaison> {
  Axe _axe = Axe.province;
  Mesure _mesure = Mesure.clics;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final demande = comparaisonProvider((periode: widget.periode, axe: _axe));
    final sansValeur = _axe == Axe.segment
        ? l10n.tousLesContacts
        : l10n.nonRenseigne;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espace.s,
      children: [
        Wrap(
          spacing: Espace.xs,
          runSpacing: Espace.xs,
          children: [
            FiltreMenu<Axe>(
              nom: l10n.comparerPar,
              valeur: _axe,
              choix: Axe.values,
              libelle: (axe) => axe.libelle(l10n),
              onChoisir: (axe) => setState(() => _axe = axe!),
            ),
            FiltreMenu<Mesure>(
              nom: l10n.mesure,
              valeur: _mesure,
              choix: Mesure.values,
              libelle: (mesure) => mesure.libelle(l10n),
              onChoisir: (mesure) => setState(() => _mesure = mesure!),
            ),
          ],
        ),
        Chargement(
          ref.watch(demande),
          squelette: const _SqueletteBarres(),
          onReessayer: () => ref.invalidate(demande),
          contenu: (lignes) => BarresTaux(
            mesure: _mesure,
            lignes: [
              for (final (:valeur, :bilan) in lignes)
                (nom: valeur.isEmpty ? sansValeur : valeur, bilan: bilan),
            ],
          ),
        ),
      ],
    );
  }
}

extension on Axe {
  String libelle(AppLocalizations l10n) => switch (this) {
    Axe.province => l10n.province,
    Axe.pays => l10n.pays,
    Axe.secteur => l10n.secteur,
    Axe.categorie => l10n.categorie,
    Axe.segment => l10n.segment,
  };
}

class _SqueletteBarres extends StatelessWidget {
  const _SqueletteBarres();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final part in [0.9, 0.6, 0.45, 0.3])
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Espace.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Espace.xs,
            children: [
              const Bloc(largeur: 96, hauteur: 12),
              FractionallySizedBox(widthFactor: part, child: const Bloc()),
            ],
          ),
        ),
    ],
  );
}
