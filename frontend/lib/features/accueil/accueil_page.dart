import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/role.dart';
import '../../core/auth/session.dart';
import '../../core/routing/routes.dart';
import '../../core/navigation/menu_plus.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/carte_liste.dart';
import '../../core/ui/etiquette.dart';
import '../../core/ui/groupe_boutons.dart';
import '../../core/ui/squelette.dart';
import '../../l10n/app_localizations.dart';
import '../campagnes/campagne_libelles.dart';
import '../campagnes/campagnes_repository.dart';
import '../statistiques/statistiques_page.dart';
import '../statistiques/statistiques_repository.dart';
import '../statistiques/tuiles_bilan.dart';

/// Tableau de bord : ce qu’on peut faire, les chiffres du mois, les campagnes
/// récentes.
class AccueilPage extends ConsumerWidget {
  const AccueilPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final session = ref.watch(sessionAfficheeProvider);
    final campagnes = session?.peut(Droit.gererCampagnes) ?? false;
    final contacts = session?.peut(Droit.gererContacts) ?? false;

    Widget titre(String libelle, VoidCallback ouvrir) => Padding(
      padding: const EdgeInsets.only(top: Espace.l, bottom: Espace.xs),
      child: Row(
        children: [
          Expanded(child: Text(libelle, style: text.titleLarge)),
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: Espace.xs),
            ),
            onPressed: ouvrir,
            child: Text(l10n.toutVoir),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.accueil), actions: const [MenuPlus()]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Espace.m),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (campagnes || contacts)
                  GroupeBoutons([
                    if (contacts)
                      FilledButton.tonalIcon(
                        onPressed: () => context.go(Routes.importContacts),
                        icon: const Icon(Icons.upload_file, size: 18),
                        label: Text(l10n.importerContacts),
                      ),
                    if (campagnes)
                      FilledButton.icon(
                        onPressed: () => context.go(Routes.nouvelleCampagne),
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(l10n.creerCampagne),
                      ),
                  ]),
                titre(
                  l10n.derniersTrenteJours,
                  () => context.go(Routes.statistiques),
                ),
                Chargement(
                  ref.watch(statistiquesProvider(Periode.mois)),
                  squelette: const SqueletteTuiles(essentiel: true),
                  onReessayer: () =>
                      ref.invalidate(statistiquesProvider(Periode.mois)),
                  contenu: (stats) => Column(
                    children: [
                      AlertePlaintes(stats.total),
                      TuilesBilan(stats.total, essentiel: true),
                    ],
                  ),
                ),
                if (campagnes) ...[
                  titre(
                    l10n.campagnesRecentes,
                    () => context.go(Routes.campagnes),
                  ),
                  Chargement(
                    ref.watch(campagnesProvider),
                    squelette: const SqueletteCartes(
                      nombre: 3,
                      ecart: Espace.xs,
                    ),
                    onReessayer: () => ref.invalidate(campagnesProvider),
                    contenu: (liste) => liste.isEmpty
                        ? Text(l10n.campagnesVideTitre)
                        : Column(
                            spacing: Espace.xs,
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
                                  onTap: () =>
                                      context.go(Routes.campagne(c.id)),
                                ),
                            ],
                          ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
