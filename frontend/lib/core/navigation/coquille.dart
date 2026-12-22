import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import 'barre_laterale.dart';
import 'section.dart';

/// Cadre commun à toutes les sections.
///
/// * Téléphone : barre du bas, le reste sous « Plus ».
/// * Tablette : barre latérale réduite aux icônes.
/// * Bureau : barre latérale avec les libellés.
class Coquille extends StatelessWidget {
  const Coquille({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _ouvrir(Section section) => shell.goBranch(
    section.index,
    // Un appui sur la section déjà ouverte ramène à son premier écran.
    initialLocation: section.index == shell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final largeur = MediaQuery.sizeOf(context).width;
    final active = Section.values[shell.currentIndex];

    if (largeur < Largeur.moyen) {
      return Scaffold(
        body: shell,
        bottomNavigationBar: _BarreDuBas(active: active, onOuvrir: _ouvrir),
      );
    }
    return Scaffold(
      body: Row(
        children: [
          BarreLaterale(
            active: active,
            etendue: largeur >= Largeur.bureau,
            onOuvrir: _ouvrir,
          ),
          Expanded(child: shell),
        ],
      ),
    );
  }
}

class _BarreDuBas extends StatelessWidget {
  const _BarreDuBas({required this.active, required this.onOuvrir});

  final Section active;
  final ValueChanged<Section> onOuvrir;

  static final _enBas = Section.values.where((s) => s.enBas).toList();
  static final _sousPlus = Section.values.where((s) => !s.enBas).toList();

  Future<void> _plus(BuildContext context) async {
    final choisie = await showModalBottomSheet<Section>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(Espace.s, 0, Espace.s, Espace.m),
          children: [
            for (final section in _sousPlus)
              ListTile(
                selected: section == active,
                leading: Icon(
                  section == active ? section.iconeActive : section.icone,
                ),
                title: Text(section.libelle(AppLocalizations.of(context))),
                onTap: () => Navigator.of(context).pop(section),
              ),
          ],
        ),
      ),
    );
    if (choisie != null) onOuvrir(choisie);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return NavigationBar(
      selectedIndex: active.enBas ? _enBas.indexOf(active) : _enBas.length,
      onDestinationSelected: (index) =>
          index < _enBas.length ? onOuvrir(_enBas[index]) : _plus(context),
      destinations: [
        for (final section in _enBas)
          NavigationDestination(
            icon: Icon(section.icone),
            selectedIcon: Icon(section.iconeActive),
            label: section.libelle(l10n),
          ),
        NavigationDestination(
          icon: const Icon(Icons.more_horiz),
          label: l10n.plus,
        ),
      ],
    );
  }
}
