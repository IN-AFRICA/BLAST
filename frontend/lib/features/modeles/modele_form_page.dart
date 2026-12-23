import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/barre_enregistrer.dart';
import '../../core/ui/confirmer.dart';
import '../../core/ui/etat_erreur.dart';
import '../../core/ui/etat_vide.dart';
import '../../core/ui/garde_modifications.dart';
import '../../l10n/app_localizations.dart';
import 'apercu_modele.dart';
import 'insertion.dart';
import 'modele.dart';
import 'modeles_repository.dart';
import 'variables.dart';

/// Création d’un modèle, ou modification quand [id] est donné.
class ModeleFormPage extends ConsumerWidget {
  const ModeleFormPage({super.key, this.id});

  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = this.id;
    final charge = id == null ? null : ref.watch(modeleProvider(id));
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(id == null ? l10n.nouveauModele : l10n.modifierModele),
        actions: [
          if (charge?.value != null) ...[
            IconButton(
              tooltip: l10n.supprimer,
              onPressed: () => supprimerAvecAccord(
                context,
                titre: l10n.supprimerModeleTitre,
                message: l10n.supprimerModeleMessage,
                supprimer: () =>
                    ref.read(modelesRepositoryProvider).supprimer(id!),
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
      body: switch (charge) {
        null => const _Formulaire(null),
        AsyncValue(value: final modele?) => _Formulaire(modele),
        AsyncValue(isLoading: true) => const Center(
          child: CircularProgressIndicator(),
        ),
        AsyncValue(hasError: true) => EtatErreur(
          onReessayer: () => ref.invalidate(modeleProvider(id!)),
        ),
        _ => EtatVide(
          icone: Icons.article_outlined,
          titre: l10n.modeleIntrouvable,
          message: l10n.modeleIntrouvableMessage,
        ),
      },
    );
  }
}

class _Formulaire extends ConsumerStatefulWidget {
  const _Formulaire(this.modele);

  /// Null pour une création.
  final Modele? modele;

  @override
  ConsumerState<_Formulaire> createState() => _FormulaireState();
}

class _FormulaireState extends ConsumerState<_Formulaire> {
  final _cle = GlobalKey<FormState>();
  late final _nom = TextEditingController(text: widget.modele?.nom);
  late final _objet = TextEditingController(text: widget.modele?.objet);
  late final _html = TextEditingController(text: widget.modele?.html);
  final _focusObjet = FocusNode();
  final _focusHtml = FocusNode();

  /// Sur petit écran, l’aperçu remplace le contenu.
  bool _apercu = false;
  bool _enCours = false;
  bool _invalide = false;

  bool get _modifie =>
      _nom.text != (widget.modele?.nom ?? '') ||
      _objet.text != (widget.modele?.objet ?? '') ||
      _html.text != (widget.modele?.html ?? '');

  @override
  void dispose() {
    _nom.dispose();
    _objet.dispose();
    _html.dispose();
    _focusObjet.dispose();
    _focusHtml.dispose();
    super.dispose();
  }

  void _inserer(
    TextEditingController controleur,
    FocusNode focus,
    String avant, [
    String apres = '',
    String defaut = '',
  ]) {
    setState(
      () => controleur.value = entourer(
        controleur.value,
        avant: avant,
        apres: apres,
        defaut: defaut,
      ),
    );
    focus.requestFocus();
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
    setState(() {
      _invalide = erreurs.isNotEmpty;
      if (_invalide) _apercu = false;
    });
    if (erreurs.isNotEmpty) {
      // Après le retour éventuel de l’aperçu au contenu.
      await WidgetsBinding.instance.endOfFrame;
      if (erreurs.first.mounted) {
        await Scrollable.ensureVisible(erreurs.first.context, alignment: 0.2);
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
              id: widget.modele?.id ?? '',
              nom: _nom.text.trim(),
              objet: _objet.text.trim(),
              html: _html.text,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GardeModifications(
      modifie: _modifie,
      enCours: _enCours,
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, contraintes) =>
                  contraintes.maxWidth >= Largeur.moyen
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _defilant(_contenu(l10n))),
                        VerticalDivider(color: BrandColors.encreTrait),
                        Expanded(child: _defilant(_rendu())),
                      ],
                    )
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            Espace.m,
                            Espace.s,
                            Espace.m,
                            0,
                          ),
                          child: SegmentedButton<bool>(
                            expandedInsets: EdgeInsets.zero,
                            segments: [
                              ButtonSegment(
                                value: false,
                                label: Text(l10n.contenu),
                              ),
                              ButtonSegment(
                                value: true,
                                label: Text(l10n.apercu),
                              ),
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
                        Expanded(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Gardé en place : il porte la validation.
                              Offstage(
                                offstage: _apercu,
                                child: _defilant(_contenu(l10n)),
                              ),
                              if (_apercu) _defilant(_rendu()),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          BarreEnregistrer(
            message: _invalide ? l10n.champsACorriger : '',
            alerte: _invalide,
            onEnregistrer: _enCours ? null : _enregistrer,
          ),
        ],
      ),
    );
  }

  Widget _defilant(Widget enfant) => SingleChildScrollView(
    padding: const EdgeInsets.all(Espace.m),
    child: enfant,
  );

  Widget _rendu() => ApercuModele(objet: _objet.text, html: _html.text);

  Widget _contenu(AppLocalizations l10n) {
    final text = Theme.of(context).textTheme;
    void changer(String _) => setState(() => _invalide = false);
    void html(String avant, String apres, [String? defaut]) =>
        _inserer(_html, _focusHtml, avant, apres, defaut ?? l10n.votreTexte);

    return Form(
      key: _cle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: Espace.xs),
          TextFormField(
            controller: _nom,
            onChanged: changer,
            textInputAction: TextInputAction.next,
            validator: (v) =>
                (v ?? '').trim().isEmpty ? l10n.champObligatoire : null,
            decoration: InputDecoration(labelText: l10n.nomModele),
          ),
          const SizedBox(height: Espace.m),
          TextFormField(
            controller: _objet,
            focusNode: _focusObjet,
            onChanged: changer,
            textInputAction: TextInputAction.next,
            validator: _validerVariables,
            decoration: InputDecoration(
              labelText: l10n.objetMessage,
              suffixIcon: Padding(
                padding: const EdgeInsets.only(right: Espace.xxs),
                child: _MenuVariables(
                  onChoisir: (v) => _inserer(_objet, _focusObjet, '{{$v}}'),
                ),
              ),
            ),
          ),
          const SizedBox(height: Espace.m),
          // Sur une seule ligne, même sur un petit téléphone.
          Row(
            children: [
              for (final (icone, nom, action) in [
                (Icons.title, l10n.titre, () => html('<h1>', '</h1>\n')),
                (Icons.notes, l10n.paragraphe, () => html('<p>', '</p>\n')),
                (
                  Icons.format_bold,
                  l10n.gras,
                  () => html('<strong>', '</strong>'),
                ),
                (
                  Icons.format_list_bulleted,
                  l10n.liste,
                  () => html('<ul>\n  <li>', '</li>\n</ul>\n'),
                ),
                (
                  Icons.link,
                  l10n.lien,
                  () => html('<a href="https://">', '</a>'),
                ),
                (
                  Icons.smart_button_outlined,
                  l10n.bouton,
                  () => html(
                    '<p><a href="https://" style="display: inline-block; '
                        'padding: 12px 24px; background-color: #004AAD; '
                        'color: #FFFFFF; text-decoration: none">',
                    '</a></p>\n',
                  ),
                ),
                (
                  Icons.image_outlined,
                  l10n.image,
                  () => html(
                    '<img src="https://" alt="',
                    '" style="max-width: 100%">\n',
                    l10n.descriptionImage,
                  ),
                ),
              ])
                Flexible(
                  child: IconButton(
                    tooltip: nom,
                    onPressed: action,
                    icon: Icon(icone),
                  ),
                ),
              Flexible(
                child: _MenuVariables(
                  onChoisir: (v) => _inserer(_html, _focusHtml, '{{$v}}'),
                ),
              ),
            ],
          ),
          const SizedBox(height: Espace.xs),
          TextFormField(
            controller: _html,
            focusNode: _focusHtml,
            onChanged: changer,
            validator: _validerVariables,
            minLines: 12,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            autocorrect: false,
            style: text.bodySmall!.copyWith(color: BrandColors.encre),
            decoration: InputDecoration(
              labelText: l10n.contenuHtml,
              alignLabelWithHint: true,
              helperText: l10n.variablesAide('{{prenom|à vous}}'),
              helperMaxLines: 3,
              errorMaxLines: 2,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuVariables extends StatelessWidget {
  const _MenuVariables({required this.onChoisir});

  /// Reçoit le nom de la variable, sans accolades.
  final ValueChanged<String> onChoisir;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MenuAnchor(
      consumeOutsideTap: true,
      menuChildren: [
        for (final variable in Variable.values)
          MenuItemButton(
            onPressed: () => onChoisir(variable.name),
            child: Text(variable._libelle(l10n)),
          ),
      ],
      builder: (context, menu, _) => IconButton(
        tooltip: l10n.insererVariable,
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
        icon: const Icon(Icons.data_object),
      ),
    );
  }
}

extension on Variable {
  String _libelle(AppLocalizations l10n) => switch (this) {
    Variable.prenom => l10n.prenom,
    Variable.nom => l10n.nom,
    Variable.entreprise => l10n.entreprise,
    Variable.poste => l10n.poste,
    Variable.secteur => l10n.secteur,
    Variable.ville => l10n.ville,
    Variable.province => l10n.province,
    Variable.pays => l10n.pays,
    Variable.email => l10n.email,
  };
}
