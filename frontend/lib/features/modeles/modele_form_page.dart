import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/barre_enregistrer.dart';
import '../../core/ui/confirmer.dart';
import '../../core/ui/etat_vide.dart';
import '../../core/ui/garde_modifications.dart';
import '../../core/ui/squelette.dart';
import '../../l10n/app_localizations.dart';
import 'apercu_modele.dart';
import 'blocs/bloc_message.dart';
import 'blocs/blocs_controller.dart';
import 'blocs/editeur_blocs.dart';
import 'editeur_html.dart';
import 'insertion.dart';
import 'menu_variables.dart';
import 'modele.dart';
import 'modeles_repository.dart';
import 'variables.dart';

/// Modification du modèle [id], ou création à partir de [depart].
class ModeleFormPage extends ConsumerWidget {
  const ModeleFormPage({super.key, this.id, this.depart});

  final String? id;
  final String? depart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = this.id;
    final demande = id == null ? departProvider(depart!) : modeleProvider(id);
    final charge = ref.watch(demande);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(id == null ? l10n.nouveauModele : l10n.modifierModele),
        actions: [
          if (id != null && charge.value != null) ...[
            IconButton(
              tooltip: l10n.supprimer,
              onPressed: () => supprimerAvecAccord(
                context,
                titre: l10n.supprimerModeleTitre,
                message: l10n.supprimerModeleMessage,
                supprimer: () =>
                    ref.read(modelesRepositoryProvider).supprimer(id),
                succes: l10n.modeleSupprime,
                apres: () {
                  ref.invalidate(modelesProvider);
                  context.go(Routes.modeles);
                },
              ),
              icon: const Icon(Icons.delete_outline),
            ),
            const SizedBox(width: Espace.xs),
          ],
        ],
      ),
      body: Chargement(
        charge,
        squelette: const SqueletteFormulaire(),
        onReessayer: () => ref.invalidate(demande),
        contenu: _Formulaire.new,
        absent: EtatVide(
          icone: Icons.article_outlined,
          titre: l10n.modeleIntrouvable,
          message: l10n.modeleIntrouvableMessage,
        ),
      ),
    );
  }
}

class _Formulaire extends ConsumerStatefulWidget {
  const _Formulaire(this.modele);

  /// Sans id pour une création.
  final Modele modele;

  @override
  ConsumerState<_Formulaire> createState() => _FormulaireState();
}

class _FormulaireState extends ConsumerState<_Formulaire> {
  final _cle = GlobalKey<FormState>();
  late final _nom = TextEditingController(text: widget.modele.nom);
  late final _objet = TextEditingController(text: widget.modele.objet);
  late final _html = TextEditingController(text: widget.modele.html);
  final _focusObjet = FocusNode();

  /// Null quand le message s’écrit en HTML.
  BlocsController? _blocs;

  bool _apercu = false;
  bool _enCours = false;
  bool _invalide = false;

  bool get _modifie =>
      _nom.text != widget.modele.nom ||
      _objet.text != widget.modele.objet ||
      switch ((_blocs, widget.modele.blocs)) {
        (final blocs?, final avant?) =>
          ecrireBlocs(blocs.blocs) != ecrireBlocs(avant),
        (null, null) => _html.text != widget.modele.html,
        _ => true,
      };

  @override
  void initState() {
    super.initState();
    if (widget.modele.blocs case final blocs?) {
      _blocs = BlocsController(blocs)..addListener(_noter);
    }
  }

  @override
  void dispose() {
    _nom.dispose();
    _objet.dispose();
    _html.dispose();
    _focusObjet.dispose();
    _blocs?.dispose();
    super.dispose();
  }

  void _noter() => setState(() {});

  void _inserer(String variable) {
    setState(
      () => _objet.value = entourer(_objet.value, avant: '{{$variable}}'),
    );
    _focusObjet.requestFocus();
  }

  String? _validerVariables(String? valeur) {
    final l10n = AppLocalizations.of(context);
    if ((valeur ?? '').trim().isEmpty) return l10n.champObligatoire;
    return switch (erreurVariables(valeur!)) {
      null => null,
      '' => l10n.accoladesOuvertes,
      final nom => l10n.variableInconnue('{{$nom}}'),
    };
  }

  Future<void> _enregistrer() async {
    if (_enCours) return;
    final erreurs = _cle.currentState!.validateGranularly();
    final correct = erreurs.isEmpty && (_blocs?.correct ?? true);
    setState(() {
      _invalide = !correct;
      if (_invalide) _apercu = false;
    });
    if (!correct) {
      // Après le retour éventuel de l’aperçu au contenu.
      await WidgetsBinding.instance.endOfFrame;
      if (erreurs.firstOrNull case final champ? when champ.mounted) {
        await Scrollable.ensureVisible(champ.context, alignment: 0.2);
      }
      return;
    }
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final messages = ScaffoldMessenger.of(context);
    setState(() => _enCours = true);
    try {
      final enregistre = await ref
          .read(modelesRepositoryProvider)
          .enregistrer(
            Modele(
              id: widget.modele.id,
              nom: _nom.text.trim(),
              objet: _objet.text.trim(),
              html: _html.text,
              blocs: _blocs?.blocs,
            ),
          );
      if (!mounted) return;
      ref.invalidate(modelesProvider);
      ref.invalidate(modeleProvider(enregistre.id));
      router.go(Routes.modeles);
      messages.showSnackBar(SnackBar(content: Text(l10n.modeleEnregistre)));
    } on Exception {
      if (!mounted) return;
      setState(() => _enCours = false);
      messages.showSnackBar(SnackBar(content: Text(l10n.operationImpossible)));
    }
  }

  Future<void> _passerEnHtml(BlocsController blocs) async {
    final l10n = AppLocalizations.of(context);
    final messages = ScaffoldMessenger.of(context);
    final oui = await confirmer(
      context,
      titre: l10n.passerEnHtmlTitre,
      message: l10n.passerEnHtmlMessage,
      action: l10n.passerEnHtml,
    );
    if (!oui || !mounted) return;
    try {
      final html = await ref
          .read(modelesRepositoryProvider)
          .rendre(blocs.blocs);
      if (!mounted) return;
      setState(() {
        _html.text = html;
        _blocs = null;
      });
      // L’éditeur l’écoute encore jusqu’à la prochaine image.
      WidgetsBinding.instance.addPostFrameCallback((_) => blocs.dispose());
    } on Exception {
      messages.showSnackBar(SnackBar(content: Text(l10n.operationImpossible)));
    }
  }

  @override
  Widget build(BuildContext context) => GardeModifications(
    modifie: _modifie,
    enCours: _enCours,
    child: Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, contraintes) =>
                _blocs == null && contraintes.maxWidth >= Largeur.moyen
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _contenu()),
                      VerticalDivider(
                        width: traitFin,
                        color: BrandColors.encreTrait,
                      ),
                      Expanded(child: _rendu()),
                    ],
                  )
                : Column(
                    children: [
                      _bascule(),
                      Expanded(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Gardé en place : il porte la validation.
                            Offstage(offstage: _apercu, child: _contenu()),
                            if (_apercu) _rendu(),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        BarreEnregistrer(
          message: _invalide
              ? AppLocalizations.of(context).champsACorriger
              : '',
          alerte: _invalide,
          onEnregistrer: _enCours ? null : _enregistrer,
        ),
      ],
    ),
  );

  Widget _bascule() {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Espace.m, Espace.s, Espace.m, 0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SegmentedButton<bool>(
          expandedInsets: EdgeInsets.zero,
          segments: [
            ButtonSegment(value: false, label: Text(l10n.contenu)),
            ButtonSegment(value: true, label: Text(l10n.apercu)),
          ],
          selected: {_apercu},
          showSelectedIcon: false,
          onSelectionChanged: (v) {
            // Referme le clavier, sinon il cache l’aperçu.
            FocusScope.of(context).unfocus();
            setState(() => _apercu = v.single);
          },
        ),
      ),
    );
  }

  Widget _defilant(Widget enfant) => SingleChildScrollView(
    padding: const EdgeInsets.all(Espace.m),
    child: enfant,
  );

  Widget _rendu() {
    final blocs = _blocs;
    if (blocs == null) {
      return _defilant(ApercuModele(objet: _objet.text, html: _html.text));
    }
    final demande = renduProvider(ecrireBlocs(blocs.blocs));
    return _defilant(
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Largeur.texte),
          child: Consumer(
            builder: (context, ref, _) => Chargement(
              ref.watch(demande),
              squelette: const SqueletteInfos(lignes: 6),
              onReessayer: () => ref.invalidate(demande),
              contenu: (html) => ApercuModele(objet: _objet.text, html: html),
            ),
          ),
        ),
      ),
    );
  }

  Widget _contenu() {
    final l10n = AppLocalizations.of(context);
    void changer() => setState(() => _invalide = false);

    final champs = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espace.m,
      children: [
        TextFormField(
          controller: _nom,
          onChanged: (_) => changer(),
          textInputAction: TextInputAction.next,
          validator: (v) =>
              (v ?? '').trim().isEmpty ? l10n.champObligatoire : null,
          decoration: InputDecoration(labelText: l10n.nomModele),
        ),
        TextFormField(
          controller: _objet,
          focusNode: _focusObjet,
          onChanged: (_) => changer(),
          textInputAction: TextInputAction.next,
          validator: _validerVariables,
          decoration: InputDecoration(
            labelText: l10n.objetMessage,
            suffixIcon: Padding(
              padding: const EdgeInsets.only(right: Espace.xxs),
              child: MenuVariables(onChoisir: _inserer),
            ),
          ),
        ),
      ],
    );
    final blocs = _blocs;
    return Form(
      key: _cle,
      child: blocs == null
          ? _defilant(
              Padding(
                padding: const EdgeInsets.only(top: Espace.xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Espace.m,
                  children: [
                    champs,
                    EditeurHtml(
                      controleur: _html,
                      onChange: changer,
                      validator: _validerVariables,
                    ),
                  ],
                ),
              ),
            )
          : EditeurBlocs(
              controleur: blocs,
              enTete: champs,
              signaler: _invalide,
              pied: TextButton(
                onPressed: () => _passerEnHtml(blocs),
                child: Text(l10n.passerEnHtml),
              ),
            ),
    );
  }
}
