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
import 'segment_libelles.dart';
import 'segments_repository.dart';

/// Segments enregistrés, avec leur audience du moment.
class SegmentsPage extends ConsumerWidget {
  const SegmentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    void creer() => context.go(Routes.nouveauSegment);

    return Scaffold(
      appBar: AppBar(
        leading: retourSection(context),
        titleSpacing: retourSection(context) == null ? null : 0,
        title: Text(l10n.segments),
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
        ref.watch(segmentsProvider),
        squelette: const SqueletteCartes(marge: EdgeInsets.all(Espace.m)),
        onReessayer: () => ref.invalidate(segmentsProvider),
        contenu: (segments) => segments.isEmpty
            ? EtatVide(
                icone: Section.segments.icone,
                titre: l10n.segmentsVideTitre,
                action: FilledButton(
                  onPressed: creer,
                  child: Text(l10n.creerSegment),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(Espace.m),
                itemCount: segments.length,
                separatorBuilder: (_, _) => const SizedBox(height: Espace.s),
                itemBuilder: (_, i) => CarteListe(
                  titre: segments[i].nom,
                  detail: resumer(segments[i].regles, l10n),
                  pied: l10n.audience(
                    segments[i].audience.joignables,
                    segments[i].audience.total,
                  ),
                  onTap: () => context.go(Routes.segment(segments[i].id)),
                ),
              ),
      ),
    );
  }
}
