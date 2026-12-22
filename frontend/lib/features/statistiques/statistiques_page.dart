import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/navigation/section.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/etat_erreur.dart';
import '../../core/ui/etat_vide.dart';
import '../../l10n/app_localizations.dart';
import '../campagnes/campagne.dart';
import 'statistiques_repository.dart';
import 'taux_clic.dart';
import 'tuiles_bilan.dart';

/// Résultats des campagnes lancées pendant une période.
class StatistiquesPage extends ConsumerStatefulWidget {
  const StatistiquesPage({super.key});

  @override
  ConsumerState<StatistiquesPage> createState() => _StatistiquesPageState();
}

class _StatistiquesPageState extends ConsumerState<StatistiquesPage> {
  Periode _periode = Periode.trimestre;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final statistiques = ref.watch(statistiquesProvider(_periode));

    Widget carte(String titre, String aide, Widget contenu) => Padding(
      padding: const EdgeInsets.only(top: Espace.m),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(Espace.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(titre, style: text.titleLarge),
              const SizedBox(height: Espace.xxs),
              Text(aide, style: text.bodySmall),
              const SizedBox(height: Espace.m),
              contenu,
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.statistiques)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Espace.m,
              Espace.m,
              Espace.m,
              Espace.xs,
            ),
            child: Wrap(
              spacing: Espace.xs,
              children: [
                for (final periode in Periode.values)
                  ChoiceChip(
                    label: Text(periode.libelle(l10n)),
                    selected: periode == _periode,
                    onSelected: (_) => setState(() => _periode = periode),
                  ),
              ],
            ),
          ),
          Expanded(
            child: switch (statistiques) {
              AsyncValue(value: (total: _, campagnes: [])) => EtatVide(
                icone: Section.statistiques.icone,
                titre: l10n.statistiquesVideTitre,
                message: l10n.statistiquesVideMessage,
              ),
              AsyncValue(value: final stats?) => SingleChildScrollView(
                padding: const EdgeInsets.all(Espace.m),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 880),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AlertePlaintes(stats.total),
                        TuilesBilan(stats.total),
                        carte(
                          l10n.tauxClicTitre,
                          l10n.tauxClicAide,
                          TauxClic(stats.campagnes),
                        ),
                        carte(
                          l10n.detailCampagnes,
                          l10n.ouverturesAide,
                          _Tableau(stats.campagnes),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              AsyncValue(isLoading: true) => const Center(
                child: CircularProgressIndicator(),
              ),
              _ => EtatErreur(
                onReessayer: () =>
                    ref.invalidate(statistiquesProvider(_periode)),
              ),
            },
          ),
        ],
      ),
    );
  }
}

extension PeriodeLibelle on Periode {
  String libelle(AppLocalizations l10n) => switch (this) {
    Periode.mois => l10n.periodeMois,
    Periode.trimestre => l10n.periodeTrimestre,
    Periode.annee => l10n.periodeAnnee,
  };
}

/// Prévient quand trop de messages sont signalés comme indésirables : Gmail
/// demande de rester sous 0,1 %, sans jamais atteindre 0,3 %.
class AlertePlaintes extends StatelessWidget {
  const AlertePlaintes(this.bilan, {super.key});

  final Bilan bilan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final taux = bilan.tauxDe(bilan.plaintes) ?? 0;
    if (taux < 0.001) return const SizedBox.shrink();
    final grave = taux >= 0.003;
    return Padding(
      padding: const EdgeInsets.only(bottom: Espace.m),
      child: Card(
        color: BrandColors.blanc,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: BrandColors.cuivre),
          borderRadius: BorderRadius.circular(Rayon.carte),
        ),
        child: Padding(
          padding: const EdgeInsets.all(Espace.m),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Espace.s,
            children: [
              Icon(
                grave ? Icons.error_outline : Icons.warning_amber,
                color: BrandColors.cuivre,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      grave ? l10n.plaintesGraves : l10n.plaintesASurveiller,
                      style: text.titleSmall,
                    ),
                    const SizedBox(height: Espace.xxs),
                    Text(
                      l10n.plaintesAide(pourcent(context, taux)),
                      style: text.bodySmall!.copyWith(color: BrandColors.encre),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tableau extends StatelessWidget {
  const _Tableau(this.campagnes);

  final List<Campagne> campagnes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, contraintes) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: contraintes.maxWidth),
          child: DataTable(
            horizontalMargin: 0,
            columnSpacing: Espace.l,
            columns: [
              DataColumn(label: Text(l10n.campagne)),
              for (final titre in [
                l10n.statEnvoyes,
                l10n.statClics,
                l10n.statOuvertures,
                l10n.statDesabonnements,
                l10n.statRebonds,
                l10n.statPlaintes,
              ])
                DataColumn(label: Text(titre), numeric: true),
            ],
            rows: [
              for (final Campagne(:nom, :bilan) in campagnes)
                DataRow(
                  cells: [
                    DataCell(Text(nom)),
                    for (final valeur in [
                      bilan.envoyes,
                      bilan.cliques,
                      bilan.ouverts,
                      bilan.desabonnes,
                      bilan.rebonds,
                      bilan.plaintes,
                    ])
                      DataCell(Text(nombre(context, valeur))),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
