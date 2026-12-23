import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../auth/session.dart';
import '../theme/brand_colors.dart';
import '../theme/tokens.dart';
import 'section.dart';

typedef ActionMenu = ({IconData icone, String libelle, VoidCallback onTap});

/// Trois points à droite de la barre du haut : les actions de l’écran, puis
/// sur téléphone les sections absentes de la barre du bas.
class MenuPlus extends ConsumerWidget {
  const MenuPlus({super.key, this.actions = const []});

  final List<ActionMenu> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionAfficheeProvider);
    final entrees = [
      ...actions,
      if (MediaQuery.sizeOf(context).width < Largeur.moyen)
        for (final section in Section.values)
          if (!section.enBas && section.ouverteA(session))
            (
              icone: section.icone,
              libelle: section.libelle(l10n),
              onTap: () =>
                  StatefulNavigationShell.of(context)
                      .goBranch(section.index, initialLocation: true),
            ),
    ];
    if (entrees.isEmpty) return const SizedBox(width: Espace.m);

    return Padding(
      padding: const EdgeInsets.only(right: Espace.xs),
      child: PopupMenuButton<void>(
        tooltip: l10n.plus,
        icon: const Icon(Icons.more_vert),
        position: PopupMenuPosition.under,
        // Le bord droit du menu s’aligne sur la marge des écrans.
        offset: const Offset(-Espace.xs, Espace.xxs),
        constraints: const BoxConstraints(minWidth: 232, maxWidth: 320),
        useRootNavigator: true,
        itemBuilder: (_) => [
          for (final (i, entree) in entrees.indexed) ...[
            if (i > 0) const PopupMenuDivider(height: traitFin),
            PopupMenuItem(
              height: 52,
              onTap: entree.onTap,
              child: Row(
                spacing: Espace.s,
                children: [
                  Icon(entree.icone, size: 22, color: BrandColors.encreDouce),
                  Expanded(child: Text(entree.libelle)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
