import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../auth/session.dart';
import '../theme/tokens.dart';
import 'section.dart';

/// Trois points à droite de la barre du haut : les actions de l’écran, puis
/// sur téléphone les sections absentes de la barre du bas.
class MenuPlus extends ConsumerWidget {
  const MenuPlus({super.key, this.actions = const []});

  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final sections = MediaQuery.sizeOf(context).width >= Largeur.moyen
        ? const <Section>[]
        : [
            for (final s in Section.values)
              if (!s.enBas && s.ouverteA(session)) s,
          ];
    if (actions.isEmpty && sections.isEmpty) {
      return const SizedBox(width: Espace.m);
    }

    return Padding(
      padding: const EdgeInsets.only(right: Espace.xs),
      child: MenuAnchor(
        consumeOutsideTap: true,
        menuChildren: [
          ...actions,
          if (actions.isNotEmpty && sections.isNotEmpty) const Divider(),
          for (final section in sections)
            MenuItemButton(
              leadingIcon: Icon(section.icone),
              onPressed: () =>
                  StatefulNavigationShell.of(context)
                      .goBranch(section.index, initialLocation: true),
              child: Text(section.libelle(l10n)),
            ),
        ],
        builder: (context, menu, _) => IconButton(
          tooltip: l10n.plus,
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          icon: const Icon(Icons.more_vert),
        ),
      ),
    );
  }
}
