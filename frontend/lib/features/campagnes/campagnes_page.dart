import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/navigation/section.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/bouton_styles.dart';
import '../../core/navigation/menu_plus.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/carte_liste.dart';
import '../../core/ui/etat_vide.dart';
import '../../core/ui/etiquette.dart';
import '../../core/ui/squelette.dart';
import '../../l10n/app_localizations.dart';
import 'campagne_libelles.dart';
import 'campagnes_repository.dart';

class CampagnesPage extends ConsumerWidget {
  const CampagnesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    void creer() => context.go(Routes.nouvelleCampagne);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.campagnes),
        actions: [
          FilledButton.icon(
            style: BoutonStyles.taille(TailleBouton.petit),
            onPressed: creer,
            icon: const Icon(Icons.add, size: 18),
            label: Text(l10n.creer),
          ),
          const MenuPlus(),
        ],
      ),
      body: Chargement(
        ref.watch(campagnesProvider),
        squelette: const SqueletteCartes(marge: EdgeInsets.all(Espace.m)),
        onReessayer: () => ref.invalidate(campagnesProvider),
        contenu: (campagnes) => campagnes.isEmpty
            ? EtatVide(
                icone: Section.campagnes.icone,
                titre: l10n.campagnesVideTitre,
                action: FilledButton(
                  onPressed: creer,
                  child: Text(l10n.creerCampagne),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(Espace.m),
                itemCount: campagnes.length,
                separatorBuilder: (_, _) => const SizedBox(height: Espace.s),
                itemBuilder: (context, i) {
                  final campagne = campagnes[i];
                  return CarteListe(
                    titre: campagne.nom,
                    etiquette: Etiquette(
                      campagne.etat.libelle(l10n),
                      ton: campagne.etat.ton,
                    ),
                    detail: cibleDe(campagne, l10n),
                    pied: avancementDe(campagne, context),
                    onTap: () => context.go(Routes.campagne(campagne.id)),
                  );
                },
              ),
      ),
    );
  }
}
