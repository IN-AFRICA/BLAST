import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/brand_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import 'bloc_libelles.dart';
import 'bloc_message.dart';
import 'blocs_controller.dart';
import 'reglages_bloc.dart';
import 'rendu_bloc.dart';

/// Composition d’un message par blocs. Le message se lit comme il sera envoyé ;
/// toucher un bloc ouvre ses réglages, sur le côté ou en bas de l’écran.
class EditeurBlocs extends StatefulWidget {
  const EditeurBlocs({
    super.key,
    required this.controleur,
    required this.enTete,
    required this.signaler,
    this.pied,
  });

  final BlocsController controleur;

  /// Au-dessus du message.
  final Widget enTete;
  final Widget? pied;

  /// Montre ce qui manque dans chaque bloc.
  final bool signaler;

  @override
  State<EditeurBlocs> createState() => _EditeurBlocsState();
}

class _EditeurBlocsState extends State<EditeurBlocs> {
  final _defilement = ScrollController();
  bool _feuilleOuverte = false;

  static const _largeurMessage = 640.0;

  @override
  void dispose() {
    _defilement.dispose();
    super.dispose();
  }

  void _montrerFin() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final places = widget.controleur.places;
    if (!mounted || places.lastOrNull?.cle != widget.controleur.choisi) return;
    _defilement.animateTo(
      _defilement.position.maxScrollExtent,
      duration: Mouvement.normal,
      curve: Mouvement.courbe,
    );
  });

  /// Sur téléphone, les réglages montent du bas ; sinon le panneau suffit.
  Future<void> _ouvrir(int? cle, {required bool large}) async {
    FocusScope.of(context).unfocus();
    widget.controleur.choisir(cle);
    if (large || _feuilleOuverte) return;
    _feuilleOuverte = true;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      barrierColor: BrandColors.encre.withValues(alpha: 0.12),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: _Panneau(
          controleur: widget.controleur,
          onAjoute: _montrerFin,
          onFermer: () => Navigator.of(context).pop(),
        ),
      ),
    );
    _feuilleOuverte = false;
    if (mounted) widget.controleur.choisir(null);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, contraintes) {
      final large = contraintes.maxWidth >= Largeur.moyen;
      final message = _message(context, large: large);
      if (!large) return message;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: message),
          VerticalDivider(width: traitFin, color: BrandColors.encreTrait),
          SizedBox(
            width: 360,
            child: _Panneau(
              controleur: widget.controleur,
              onAjoute: _montrerFin,
            ),
          ),
        ],
      );
    },
  );

  Widget _message(BuildContext context, {required bool large}) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, contraintes) {
        final cote = max(
          Espace.m,
          (contraintes.maxWidth - _largeurMessage) / 2,
        );
        return ListenableBuilder(
          listenable: widget.controleur,
          builder: (context, _) {
            final places = widget.controleur.places;
            return CustomScrollView(
              controller: _defilement,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(cote, Espace.m, cote, Espace.m),
                  sliver: SliverToBoxAdapter(child: widget.enTete),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: cote),
                  sliver: DecoratedSliver(
                    decoration: BoxDecoration(
                      color: BrandColors.blanc,
                      border: Border.all(color: BrandColors.encreTrait),
                      borderRadius: BorderRadius.circular(Rayon.champ),
                    ),
                    sliver: SliverPadding(
                      padding: const EdgeInsets.all(Espace.xs),
                      sliver: SliverReorderableList(
                        itemCount: places.length,
                        onReorderItem: widget.controleur.deplacer,
                        proxyDecorator: (bloc, _, _) => Material(
                          elevation: 6,
                          shadowColor: BrandColors.encre.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(Rayon.petit),
                          child: bloc,
                        ),
                        itemBuilder: (context, i) => _Bloc(
                          key: ValueKey(places[i].cle),
                          rang: i,
                          bloc: places[i].bloc,
                          choisi: places[i].cle == widget.controleur.choisi,
                          signaler: widget.signaler,
                          poignee: large,
                          onTap: () => _ouvrir(places[i].cle, large: large),
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(cote, Espace.s, cote, Espace.xl),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      spacing: Espace.xs,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.tonalIcon(
                            onPressed: () => _ouvrir(null, large: large),
                            icon: const Icon(Icons.add, size: 20),
                            label: Text(l10n.ajouterBloc),
                          ),
                        ),
                        ?widget.pied,
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _Bloc extends StatefulWidget {
  const _Bloc({
    super.key,
    required this.rang,
    required this.bloc,
    required this.choisi,
    required this.signaler,
    required this.poignee,
    required this.onTap,
  });

  final int rang;
  final BlocMessage bloc;
  final bool choisi;
  final bool signaler;

  /// Une souris déplace le bloc par sa poignée, un doigt par un appui long.
  final bool poignee;
  final VoidCallback onTap;

  @override
  State<_Bloc> createState() => _BlocState();
}

class _BlocState extends State<_Bloc> {
  @override
  void initState() {
    super.initState();
    if (widget.choisi) _montrer();
  }

  @override
  void didUpdateWidget(_Bloc ancien) {
    super.didUpdateWidget(ancien);
    if (widget.choisi && !ancien.choisi) _montrer();
  }

  void _montrer() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    Scrollable.ensureVisible(
      context,
      alignment: 0.12,
      duration: Mouvement.normal,
      curve: Mouvement.courbe,
    );
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final erreur = widget.signaler ? widget.bloc.erreur : null;
    final rayon = BorderRadius.circular(Rayon.petit);
    final contenu = Semantics(
      button: true,
      selected: widget.choisi,
      label: widget.bloc.type.libelle(l10n),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: rayon,
        child: AnimatedContainer(
          duration: Mouvement.rapide,
          width: double.infinity,
          padding: const EdgeInsets.all(Espace.xs),
          decoration: BoxDecoration(
            borderRadius: rayon,
            border: Border.all(
              width: 1.5,
              color: erreur != null
                  ? BrandColors.cuivre
                  : widget.choisi
                  ? BrandColors.cobalt
                  : Colors.transparent,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Espace.xs,
            children: [
              IgnorePointer(child: RenduBloc(widget.bloc)),
              if (erreur != null)
                Text(
                  erreur.libelle(l10n),
                  style: Theme.of(context).textTheme.bodySmall!
                      .copyWith(color: BrandColors.cuivre),
                ),
            ],
          ),
        ),
      ),
    );
    return Material(
      color: Colors.transparent,
      child: widget.poignee
          ? Row(
              children: [
                ReorderableDragStartListener(
                  index: widget.rang,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.grab,
                    child: Padding(
                      padding: const EdgeInsets.all(Espace.xxs),
                      child: Icon(
                        Icons.drag_indicator,
                        size: 20,
                        color: BrandColors.encreBordure,
                      ),
                    ),
                  ),
                ),
                Expanded(child: contenu),
              ],
            )
          : ReorderableDelayedDragStartListener(
              index: widget.rang,
              child: contenu,
            ),
    );
  }
}

/// Réglages du bloc choisi, ou blocs à ajouter.
class _Panneau extends StatefulWidget {
  const _Panneau({
    required this.controleur,
    required this.onAjoute,
    this.onFermer,
  });

  final BlocsController controleur;
  final VoidCallback onAjoute;

  /// Null quand le panneau reste à l’écran.
  final VoidCallback? onFermer;

  @override
  State<_Panneau> createState() => _PanneauState();
}

class _PanneauState extends State<_Panneau> {
  /// Clé du bloc après lequel on ajoute.
  int? _apres;

  void _ajouter(TypeBloc type) {
    setState(() => _apres = null);
    widget.controleur.ajouter(BlocMessage(type));
    widget.onAjoute();
    if (type == TypeBloc.separateur) widget.onFermer?.call();
  }

  void _supprimer(int cle) {
    final l10n = AppLocalizations.of(context);
    final controleur = widget.controleur;
    final rang = controleur.rang(cle);
    final place = controleur.places[rang];
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.blocSupprime),
          action: SnackBarAction(
            label: l10n.retablir,
            onPressed: () => controleur.remettre(rang, place),
          ),
        ),
      );
    controleur.retirer(cle);
    widget.onFermer?.call();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controleur,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context);
      final text = Theme.of(context).textTheme;
      final choisi = widget.controleur.choisi;
      final bloc = widget.controleur.bloc(choisi);
      final reglages = choisi != null && bloc != null && _apres != choisi;
      final dernier = widget.controleur.places.length - 1;
      final rang = choisi == null ? -1 : widget.controleur.rang(choisi);

      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          Espace.m,
          widget.onFermer == null ? Espace.m : 0,
          Espace.m,
          Espace.l,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Espace.s,
          children: [
            Text(
              reglages ? bloc.type.libelle(l10n) : l10n.ajouterBloc,
              style: text.titleLarge,
            ),
            if (!reglages)
              _Palette(onChoisir: _ajouter)
            else ...[
              Row(
                children: [
                  for (final (icone, nom, action) in [
                    (
                      Icons.arrow_upward,
                      l10n.monter,
                      rang == 0
                          ? null
                          : () => widget.controleur.deplacer(rang, rang - 1),
                    ),
                    (
                      Icons.arrow_downward,
                      l10n.descendre,
                      rang == dernier
                          ? null
                          : () => widget.controleur.deplacer(rang, rang + 1),
                    ),
                    (
                      Icons.add,
                      l10n.ajouterApres,
                      () => setState(() => _apres = choisi),
                    ),
                    (
                      Icons.copy_outlined,
                      l10n.dupliquer,
                      () => widget.controleur.ajouter(bloc),
                    ),
                    (
                      Icons.delete_outline,
                      l10n.supprimer,
                      () => _supprimer(choisi),
                    ),
                  ])
                    IconButton(
                      tooltip: nom,
                      onPressed: action,
                      icon: Icon(icone),
                    ),
                ],
              ),
              const SizedBox(height: Espace.xxs),
              ReglagesBloc(
                key: ValueKey(choisi),
                bloc: bloc,
                onChange: (b) => widget.controleur.remplacer(choisi, b),
              ),
            ],
          ],
        ),
      );
    },
  );
}

class _Palette extends StatelessWidget {
  const _Palette({required this.onChoisir});

  final ValueChanged<TypeBloc> onChoisir;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return GridView(
      shrinkWrap: true,
      primary: false,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 190,
        mainAxisExtent: 56,
        mainAxisSpacing: Espace.xs,
        crossAxisSpacing: Espace.xs,
      ),
      children: [
        for (final type in TypeBloc.values)
          Material(
            color: BrandColors.brume,
            borderRadius: BorderRadius.circular(Rayon.champ),
            child: InkWell(
              onTap: () => onChoisir(type),
              borderRadius: BorderRadius.circular(Rayon.champ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Espace.s),
                child: Row(
                  spacing: Espace.s,
                  children: [
                    Icon(type.icone, size: 22, color: BrandColors.cobalt),
                    Expanded(
                      child: Text(
                        type.libelle(l10n),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
