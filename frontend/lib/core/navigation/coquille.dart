import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../auth/session.dart';
import '../routing/routes.dart';
import '../theme/brand_colors.dart';
import '../theme/tokens.dart';
import 'barre_laterale.dart';
import 'section.dart';

/// Cadre commun à toutes les sections.
///
/// * Téléphone : barre du bas. Les sections qui n’y sont pas s’ouvrent en
///   plein écran depuis le menu du haut, avec un bouton retour.
/// * Tablette : barre latérale réduite aux icônes.
/// * Bureau : barre latérale avec les libellés.
///
/// Les sections ne s’empilent pas : le retour ramène d’un écran à part à la
/// section d’où il a été ouvert, puis à l’accueil, puis quitte Blast.
class Coquille extends ConsumerStatefulWidget {
  const Coquille({super.key, required this.shell, required this.adresse});

  final StatefulNavigationShell shell;
  final String adresse;

  @override
  ConsumerState<Coquille> createState() => _CoquilleState();
}

class _CoquilleState extends ConsumerState<Coquille>
    with SingleTickerProviderStateMixin {
  late final _arrivee = AnimationController(
    vsync: this,
    duration: Mouvement.normal,
    value: 1,
  );

  /// Dernière section de la barre du bas à avoir été ouverte.
  Section _origine = Section.accueil;

  Section get _active => Section.values[widget.shell.currentIndex];

  @override
  void initState() {
    super.initState();
    if (_active.enBas) _origine = _active;
  }

  @override
  void didUpdateWidget(Coquille ancienne) {
    super.didUpdateWidget(ancienne);
    if (_active.enBas) {
      _origine = _active;
      _arrivee.value = 1;
    } else if (ancienne.shell.currentIndex != widget.shell.currentIndex &&
        !MediaQuery.disableAnimationsOf(context)) {
      _arrivee.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _arrivee.dispose();
    super.dispose();
  }

  void _ouvrir(Section section) => widget.shell.goBranch(
    section.index,
    // Un appui sur la section déjà ouverte ramène à son premier écran.
    initialLocation: section == _active,
  );

  void _revenir() =>
      widget.shell.goBranch((_active.enBas ? Section.accueil : _origine).index);

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionAfficheeProvider);
    final sections = Section.values.where((s) => s.ouverteA(session)).toList();
    final largeur = MediaQuery.sizeOf(context).width;

    return PopScope(
      // N’est consulté qu’au premier écran d’une section.
      canPop: _active == Section.accueil,
      onPopInvokedWithResult: (sorti, _) {
        if (!sorti) _revenir();
      },
      child: largeur < Largeur.moyen
          ? Scaffold(
              body: SafeArea(
                top: false,
                bottom: !_active.enBas,
                child: FadeTransition(
                  opacity: _arrivee,
                  child: SlideTransition(
                    position: _arrivee
                        .drive(CurveTween(curve: Mouvement.courbe))
                        .drive(
                          Tween(begin: const Offset(0.15, 0), end: Offset.zero),
                        ),
                    child: widget.shell,
                  ),
                ),
              ),
              bottomNavigationBar: _active.enBas
                  ? _BarreDuBas(
                      sections: sections,
                      active: _active,
                      adresse: widget.adresse,
                      onOuvrir: _ouvrir,
                    )
                  : null,
            )
          : Scaffold(
              body: Row(
                children: [
                  BarreLaterale(
                    sections: sections,
                    active: _active,
                    etendue: largeur >= Largeur.bureau,
                    onOuvrir: _ouvrir,
                  ),
                  Expanded(child: widget.shell),
                ],
              ),
            ),
    );
  }
}

/// Retour d’un écran à part vers la section d’où il a été ouvert, comme le
/// geste du téléphone. Null quand la barre latérale est là.
Widget? retourSection(BuildContext context) =>
    MediaQuery.sizeOf(context).width < Largeur.moyen
    ? BackButton(
        onPressed: () => Navigator.of(context, rootNavigator: true).maybePop(),
      )
    : null;

/// Vrai quand la pagination des contacts est à l’écran.
final paginationVisibleProvider =
    NotifierProvider.autoDispose<PaginationVisible, bool>(
      PaginationVisible.new,
    );

class PaginationVisible extends Notifier<bool> {
  @override
  bool build() => false;

  void noter(bool visible) => state = visible;
}

class _BarreDuBas extends ConsumerWidget {
  const _BarreDuBas({
    required this.sections,
    required this.active,
    required this.adresse,
    required this.onOuvrir,
  });

  final List<Section> sections;
  final Section active;
  final String adresse;
  final ValueChanged<Section> onOuvrir;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final enBas = sections.where((s) => s.enBas).toList();
    // La bordure de la pagination prend le relais : elle semble se détacher de
    // la barre et monter avec la liste.
    final relayee =
        ref.watch(paginationVisibleProvider) && adresse == Routes.contacts;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: relayee ? Colors.transparent : BrandColors.encreBarre,
            width: traitFin,
          ),
        ),
      ),
      child: NavigationBar(
        selectedIndex: enBas.indexOf(active),
        onDestinationSelected: (index) => onOuvrir(enBas[index]),
        destinations: [
          for (final section in enBas)
            NavigationDestination(
              icon: Icon(section.icone),
              selectedIcon: Icon(section.iconeActive),
              label: section.libelle(l10n),
            ),
        ],
      ),
    );
  }
}
