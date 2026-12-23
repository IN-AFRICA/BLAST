import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/navigation/section.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/navigation/menu_plus.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/etat_vide.dart';
import '../../core/ui/squelette.dart';
import '../../l10n/app_localizations.dart';
import '../campagnes/campagne.dart';
import 'barres_taux.dart';
import 'comparaison.dart';
import 'statistiques_repository.dart';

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

    Widget carte(String titre, Widget contenu) => Padding(
      padding: const EdgeInsets.only(top: Espace.s),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(Espace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(titre, style: text.titleLarge),
              const SizedBox(height: Espace.s),
              contenu,
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.statistiques),
        actions: const [MenuPlus()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Espace.m, Espace.s, Espace.m, 0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: SegmentedButton<Periode>(
                expandedInsets: EdgeInsets.zero,
                showSelectedIcon: false,
                segments: [
                  for (final periode in Periode.values)
                    ButtonSegment(
                      value: periode,
                      label: Text(periode.libelle(l10n)),
                    ),
                ],
                selected: {_periode},
                onSelectionChanged: (v) => setState(() => _periode = v.single),
              ),
            ),
          ),
          Expanded(
            child: Chargement(
              ref.watch(statistiquesProvider(_periode)),
              squelette: const SqueletteBilan(),
              onReessayer: () => ref.invalidate(statistiquesProvider(_periode)),
              contenu: (stats) => stats.campagnes.isEmpty
                  ? EtatVide(
                      icone: Section.statistiques.icone,
                      titre: l10n.statistiquesVideTitre,
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(Espace.m),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 880),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AlertePlaintes(stats.total),
                              TuilesBilan(stats.total),
                              carte(l10n.comparaison, Comparaison(_periode)),
                              carte(
                                l10n.tauxClicTitre,
                                BarresTaux(
                                  lignes: [
                                    for (final c in stats.campagnes)
                                      (nom: c.nom, bilan: c.bilan),
                                  ],
                                ),
                              ),
                              carte(
                                l10n.detailCampagnes,
                                _Detail(stats.campagnes),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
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

/// Tableau quand la place le permet ; sur téléphone, les chiffres de chaque
/// campagne sous son nom.
class _Detail extends StatelessWidget {
  const _Detail(this.campagnes);

  final List<Campagne> campagnes;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, contraintes) => contraintes.maxWidth >= Largeur.tablette
        ? _Tableau(campagnes)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, campagne) in campagnes.indexed) ...[
                if (i > 0) const Divider(height: Espace.l),
                _Chiffres(campagne),
              ],
            ],
          ),
  );
}

class _Chiffres extends StatelessWidget {
  const _Chiffres(this.campagne);

  final Campagne campagne;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final bilan = campagne.bilan;

    Widget ligne(String libelle, int valeur) => MergeSemantics(
      child: Row(
        spacing: Espace.xs,
        children: [
          Expanded(
            child: Text(
              libelle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall,
            ),
          ),
          Text(nombre(context, valeur), style: text.titleSmall),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espace.xxs,
      children: [
        Text(campagne.nom, style: text.titleSmall),
        Row(
          spacing: Espace.l,
          children: [
            Expanded(
              child: Column(
                spacing: Espace.xxs,
                children: [
                  ligne(l10n.statEnvoyes, bilan.envoyes),
                  ligne(l10n.statClics, bilan.cliques),
                  ligne(l10n.statOuvertures, bilan.ouverts),
                ],
              ),
            ),
            Expanded(
              child: Column(
                spacing: Espace.xxs,
                children: [
                  ligne(l10n.statDesabonnements, bilan.desabonnes),
                  ligne(l10n.statRebonds, bilan.rebonds),
                  ligne(l10n.statPlaintes, bilan.plaintes),
                ],
              ),
            ),
          ],
        ),
      ],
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

/// À la place des chiffres et des cartes d’un bilan.
class SqueletteBilan extends StatelessWidget {
  const SqueletteBilan({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(Espace.m),
    child: Center(
      child: SizedBox(
        width: 880,
        child: Column(
          spacing: Espace.s,
          children: [SqueletteTuiles(), SqueletteInfos(), SqueletteInfos()],
        ),
      ),
    ),
  );
}
