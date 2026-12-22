import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/navigation/section.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/bouton_styles.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/etat_erreur.dart';
import '../../core/ui/etat_vide.dart';
import '../../l10n/app_localizations.dart';
import 'segment.dart';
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
      body: switch (ref.watch(segmentsProvider)) {
        AsyncValue(value: []) => EtatVide(
          icone: Section.segments.icone,
          titre: l10n.segmentsVideTitre,
          message: l10n.segmentsVideMessage,
          action: FilledButton(
            onPressed: creer,
            child: Text(l10n.creerSegment),
          ),
        ),
        AsyncValue(value: final segments?) => ListView.separated(
          padding: const EdgeInsets.all(Espace.l),
          itemCount: segments.length,
          separatorBuilder: (_, _) => const SizedBox(height: Espace.m),
          itemBuilder: (_, i) => _Carte(segments[i]),
        ),
        AsyncValue(isLoading: true) => const Center(
          child: CircularProgressIndicator(),
        ),
        _ => EtatErreur(onReessayer: () => ref.invalidate(segmentsProvider)),
      },
    );
  }
}

class _Carte extends StatelessWidget {
  const _Carte(this.segment);

  final Segment segment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 880),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.go(Routes.segment(segment.id)),
            child: Padding(
              padding: const EdgeInsets.all(Espace.l),
              child: Row(
                spacing: Espace.m,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(segment.nom, style: text.titleLarge),
                        const SizedBox(height: Espace.xs),
                        Text(
                          resumer(segment.regles, l10n),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall,
                        ),
                        const SizedBox(height: Espace.s),
                        Text(
                          l10n.audience(
                            segment.audience.joignables,
                            segment.audience.total,
                          ),
                          style: text.titleSmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
