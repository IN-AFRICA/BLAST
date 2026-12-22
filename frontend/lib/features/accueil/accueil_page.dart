import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/role.dart';
import '../../core/auth/session.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/carte_liste.dart';
import '../../core/ui/etat_erreur.dart';
import '../../core/ui/etiquette.dart';
import '../../l10n/app_localizations.dart';
import '../campagnes/campagne_libelles.dart';
import '../campagnes/campagnes_repository.dart';
import '../statistiques/statistiques_page.dart';
import '../statistiques/statistiques_repository.dart';
import '../statistiques/tuiles_bilan.dart';

/// Tableau de bord : ce qu’on peut faire, les campagnes récentes, les chiffres
/// du mois.
class AccueilPage extends ConsumerWidget {
  const AccueilPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final session = ref.watch(sessionProvider);
    final campagnes = session?.peut(Droit.gererCampagnes) ?? false;
    final contacts = session?.peut(Droit.gererContacts) ?? false;

    const attente = Padding(
      padding: EdgeInsets.all(Espace.l),
      child: Center(child: CircularProgressIndicator()),
    );

    Widget titre(String libelle, VoidCallback ouvrir) => Padding(
      padding: const EdgeInsets.only(top: Espace.l, bottom: Espace.xs),
      child: Row(
        children: [
          Expanded(child: Text(libelle, style: text.titleLarge)),
          TextButton(onPressed: ouvrir, child: Text(l10n.toutVoir)),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.accueil)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Espace.m),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.accueilSlogan, style: text.bodyLarge),
                if (campagnes || contacts) ...[
                  const SizedBox(height: Espace.m),
                  Wrap(
                    spacing: Espace.s,
                    runSpacing: Espace.s,
                    children: [
                      if (campagnes)
                        FilledButton.icon(
                          onPressed: () => context.go(Routes.nouvelleCampagne),
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(l10n.creerCampagne),
                        ),
                      if (contacts)
                        FilledButton.tonal(
                          onPressed: () => context.go(Routes.importContacts),
                          child: Text(l10n.importerContacts),
                        ),
                    ],
                  ),
                ],
                titre(l10n.periodeMois, () => context.go(Routes.statistiques)),
                switch (ref.watch(statistiquesProvider(Periode.mois))) {
                  AsyncValue(value: final stats?) => Column(
                    children: [
                      AlertePlaintes(stats.total),
                      TuilesBilan(stats.total),
                    ],
                  ),
                  AsyncValue(isLoading: true) => attente,
                  _ => EtatErreur(
                    onReessayer: () =>
                        ref.invalidate(statistiquesProvider(Periode.mois)),
                  ),
                },
                if (campagnes) ...[
                  titre(
                    l10n.campagnesRecentes,
                    () => context.go(Routes.campagnes),
                  ),
                  switch (ref.watch(campagnesProvider)) {
                    AsyncValue(value: []) => Text(l10n.campagnesVideMessage),
                    AsyncValue(value: final liste?) => Column(
                      spacing: Espace.s,
                      children: [
                        for (final c in liste.take(3))
                          CarteListe(
                            titre: c.nom,
                            etiquette: Etiquette(
                              c.etat.libelle(l10n),
                              ton: c.etat.ton,
                            ),
                            detail: cibleDe(c, l10n),
                            pied: avancementDe(c, context),
                            onTap: () => context.go(Routes.campagne(c.id)),
                          ),
                      ],
                    ),
                    AsyncValue(isLoading: true) => attente,
                    _ => EtatErreur(
                      onReessayer: () => ref.invalidate(campagnesProvider),
                    ),
                  },
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
