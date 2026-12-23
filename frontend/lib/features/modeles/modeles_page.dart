import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/navigation/section.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/bouton_styles.dart';
import '../../core/navigation/coquille.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/carte_liste.dart';
import '../../core/ui/etat_vide.dart';
import '../../core/ui/squelette.dart';
import '../../l10n/app_localizations.dart';
import 'modele.dart';
import 'modeles_repository.dart';

/// Modèles de messages enregistrés.
class ModelesPage extends ConsumerWidget {
  const ModelesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    void creer() => context.go(Routes.nouveauModele);

    String pied(Modele modele) => switch (modele.modifieLe) {
      final date? => l10n.modifieLe(
        MaterialLocalizations.of(context).formatShortDate(date),
      ),
      null => '',
    };

    return Scaffold(
      appBar: AppBar(
        leading: retourSection(context),
        titleSpacing: retourSection(context) == null ? null : 0,
        title: Text(l10n.modeles),
        actions: [
          FilledButton.icon(
            style: BoutonStyles.taille(TailleBouton.petit),
            onPressed: creer,
            icon: const Icon(Icons.add, size: 18),
            label: Text(l10n.creer),
          ),
          const SizedBox(width: Espace.m),
        ],
      ),
      body: Chargement(
        ref.watch(modelesProvider),
        squelette: const SqueletteCartes(marge: EdgeInsets.all(Espace.m)),
        onReessayer: () => ref.invalidate(modelesProvider),
        contenu: (modeles) => modeles.isEmpty
            ? EtatVide(
                icone: Section.modeles.icone,
                titre: l10n.modelesVideTitre,
                action: FilledButton(
                  onPressed: creer,
                  child: Text(l10n.creerModele),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(Espace.m),
                itemCount: modeles.length,
                separatorBuilder: (_, _) => const SizedBox(height: Espace.s),
                itemBuilder: (_, i) => CarteListe(
                  titre: modeles[i].nom,
                  detail: l10n.objetDuMessage(modeles[i].objet),
                  pied: pied(modeles[i]),
                  onTap: () => context.go(Routes.modele(modeles[i].id)),
                ),
              ),
      ),
    );
  }
}
