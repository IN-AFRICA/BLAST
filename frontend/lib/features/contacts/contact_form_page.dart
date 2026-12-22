import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/routes.dart';
import '../../core/texte.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/champ_suggere.dart';
import '../../core/ui/confirmer.dart';
import '../../l10n/app_localizations.dart';
import 'contact.dart';
import 'contact_page.dart';
import 'contacts_repository.dart';
import 'saisie_consentement.dart';

/// Ajout d’un contact, ou modification quand [id] est donné.
class ContactFormPage extends StatelessWidget {
  const ContactFormPage({super.key, this.id});

  final String? id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final id = this.id;
    return Scaffold(
      appBar: AppBar(
        title: Text(id == null ? l10n.nouveauContact : l10n.modifierContact),
      ),
      body: id == null
          ? const _Formulaire(null)
          : ChargementContact(id: id, builder: _Formulaire.new),
    );
  }
}

const _tailles = ['1 à 10', '11 à 50', '51 à 200', '201 à 500', 'Plus de 500'];

class _Formulaire extends ConsumerStatefulWidget {
  const _Formulaire(this.contact);

  /// Null pour un ajout.
  final Contact? contact;

  @override
  ConsumerState<_Formulaire> createState() => _FormulaireState();
}

class _FormulaireState extends ConsumerState<_Formulaire> {
  final _cle = GlobalKey<FormState>();
  late final Contact? _initial = widget.contact;

  late final _email = _champ(_initial?.email);
  late final _nom = _champ(_initial?.nom);
  late final _entreprise = _champ(_initial?.entreprise);
  late final _poste = _champ(_initial?.poste);
  late final _secteur = _champ(_initial?.secteur);
  late final _taille = _champ(_initial?.taille);
  late final _categorie = _champ(_initial?.categorie);
  late final _ville = _champ(_initial?.ville);
  late final _province = _champ(_initial?.province);
  late final _pays = _champ(_initial?.pays);
  final _nouveauTag = TextEditingController();
  final _consentement = ConsentementController();
  final _controleurs = <TextEditingController>[];

  late final List<String> _tags = [...?_initial?.tags];

  bool _modifie = false;
  bool _enCours = false;
  String? _erreur;

  /// Adresse refusée par le serveur, car elle appartient à un autre contact.
  String? _emailPris;

  TextEditingController _champ(String? texte) {
    final controleur = TextEditingController(text: texte);
    _controleurs.add(controleur);
    return controleur;
  }

  @override
  void initState() {
    super.initState();
    _consentement.addListener(_noterModification);
  }

  @override
  void dispose() {
    for (final controleur in _controleurs) {
      controleur.dispose();
    }
    _nouveauTag.dispose();
    _consentement.dispose();
    super.dispose();
  }

  void _noterModification() {
    if (!_modifie) setState(() => _modifie = true);
  }

  void _ajouterTag() {
    final tag = _nouveauTag.text.trim();
    if (tag.isEmpty) return;
    // Reprend l’écriture existante plutôt que de créer un presque doublon.
    final connus = [..._tags, ...?ref.read(choixFiltresProvider).value?.tags];
    final retenu =
        connus.where((t) => simplifier(t) == simplifier(tag)).firstOrNull ??
        tag;
    setState(() {
      if (!_tags.contains(retenu)) _tags.add(retenu);
      _modifie = true;
      _nouveauTag.clear();
    });
  }

  /// Contrôle le formulaire et remonte au premier champ en erreur : sur
  /// téléphone, il est souvent hors de l’écran.
  bool _valider() {
    final erreurs = _cle.currentState!.validateGranularly();
    if (erreurs.isEmpty) return true;
    Scrollable.ensureVisible(
      erreurs.first.context,
      alignment: 0.2,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : Mouvement.normal,
      curve: Mouvement.courbe,
    );
    return false;
  }

  Future<void> _enregistrer() async {
    // Un centre d’intérêt tapé sans appuyer sur « Ajouter » compte aussi.
    _ajouterTag();
    if (_enCours || !_valider()) return;
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final messages = ScaffoldMessenger.of(context);
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    final contact = Contact(
      id: _initial?.id ?? '',
      email: _email.text.trim().toLowerCase(),
      nom: _nom.text.trim(),
      entreprise: _entreprise.text.trim(),
      poste: _poste.text.trim(),
      secteur: _secteur.text.trim(),
      taille: _taille.text.trim(),
      categorie: _categorie.text.trim(),
      ville: _ville.text.trim(),
      province: _province.text.trim(),
      pays: _pays.text.trim(),
      tags: List.unmodifiable(_tags),
      statut: _initial?.statut ?? StatutContact.actif,
      consentement: _initial?.consentement ?? _consentement.valeur,
    );
    String? erreur;
    try {
      final enregistre = await ref
          .read(contactsRepositoryProvider)
          .enregistrer(contact);
      if (!mounted) return;
      ref.invalidate(contactsProvider);
      ref.invalidate(choixFiltresProvider);
      ref.invalidate(contactProvider(enregistre.id));
      router.go(Routes.contact(enregistre.id));
      messages.showSnackBar(SnackBar(content: Text(l10n.contactEnregistre)));
      return;
    } on AdresseDejaUtilisee {
      _emailPris = contact.email;
    } on Exception {
      erreur = l10n.operationImpossible;
    }
    if (!mounted) return;
    setState(() {
      _enCours = false;
      _erreur = erreur;
    });
    // Montre l’adresse refusée sous son champ.
    _valider();
  }

  Future<void> _quitter() async {
    final l10n = AppLocalizations.of(context);
    final oui = await confirmer(
      context,
      titre: l10n.abandonnerTitre,
      message: l10n.abandonnerMessage,
      action: l10n.abandonner,
      danger: true,
    );
    if (!oui || !mounted) return;
    setState(() => _modifie = false);
    // PopScope doit d’abord se reconstruire pour autoriser le retour.
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.of(context).pop();
  }

  String? _validerEmail(String? valeur) {
    final l10n = AppLocalizations.of(context);
    final email = (valeur ?? '').trim().toLowerCase();
    if (!emailValide(email)) return l10n.emailInvalide;
    return email == _emailPris ? l10n.adresseDejaUtilisee : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final choix = ref.watch(choixFiltresProvider).value;

    Widget simple(TextEditingController controleur, String libelle) =>
        TextFormField(
          controller: controleur,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: libelle),
        );
    Widget suggere(
      TextEditingController controleur,
      String libelle,
      List<String>? suggestions,
    ) => ChampSuggere(
      controller: controleur,
      libelle: libelle,
      suggestions: suggestions ?? const [],
    );

    return PopScope(
      canPop: !_modifie && !_enCours,
      onPopInvokedWithResult: (sorti, _) {
        if (!sorti && !_enCours) _quitter();
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Espace.l),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Largeur.texte),
            child: Form(
              key: _cle,
              onChanged: _noterModification,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Groupe(l10n.identite, [
                    TextFormField(
                      controller: _email,
                      validator: _validerEmail,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      decoration: InputDecoration(labelText: l10n.email),
                    ),
                    simple(_nom, l10n.nomComplet),
                  ]),
                  _Groupe(l10n.activite, [
                    simple(_entreprise, l10n.entreprise),
                    simple(_poste, l10n.poste),
                    suggere(_secteur, l10n.secteur, choix?.secteurs),
                    suggere(_taille, l10n.tailleEntreprise, _tailles),
                    suggere(_categorie, l10n.categorie, choix?.categories),
                  ]),
                  _Groupe(l10n.localisation, [
                    suggere(_ville, l10n.ville, choix?.villes),
                    suggere(_province, l10n.province, choix?.provinces),
                    suggere(_pays, l10n.pays, choix?.pays),
                  ]),
                  Text(l10n.centresInteret, style: text.titleLarge),
                  const SizedBox(height: Espace.m),
                  Wrap(
                    spacing: Espace.xs,
                    runSpacing: Espace.xs,
                    children: [
                      for (final tag in {...?choix?.tags, ..._tags})
                        FilterChip(
                          label: Text(tag),
                          selected: _tags.contains(tag),
                          onSelected: (oui) => setState(() {
                            oui ? _tags.add(tag) : _tags.remove(tag);
                            _modifie = true;
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: Espace.m),
                  TextField(
                    controller: _nouveauTag,
                    onSubmitted: (_) => _ajouterTag(),
                    decoration: InputDecoration(
                      labelText: l10n.autreCentreInteret,
                      suffixIcon: Padding(
                        padding: const EdgeInsets.only(right: Espace.xxs),
                        child: IconButton(
                          tooltip: l10n.ajouter,
                          onPressed: _ajouterTag,
                          icon: const Icon(Icons.add),
                        ),
                      ),
                    ),
                  ),
                  // Une preuve enregistrée ne se modifie pas.
                  if (_initial?.consentement == null) ...[
                    const SizedBox(height: Espace.xl),
                    Text(
                      l10n.consentementQuestionContact,
                      style: text.titleLarge,
                    ),
                    const SizedBox(height: Espace.m),
                    SaisieConsentement(
                      controller: _consentement,
                      detailNon: l10n.contactSansConsentement,
                      detailOui: l10n.contactAvecConsentement,
                    ),
                  ],
                  if (_erreur != null) ...[
                    const SizedBox(height: Espace.m),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _erreur!,
                        style: text.bodyMedium!.copyWith(
                          color: BrandColors.cuivre,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: Espace.xl),
                  Wrap(
                    spacing: Espace.s,
                    runSpacing: Espace.s,
                    children: [
                      FilledButton.tonal(
                        onPressed: _enCours
                            ? null
                            : () => Navigator.of(context).maybePop(),
                        child: Text(l10n.annuler),
                      ),
                      FilledButton(
                        onPressed: _enCours ? null : _enregistrer,
                        child: Text(l10n.enregistrer),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Champs sous un titre, sur deux colonnes quand la place le permet.
class _Groupe extends StatelessWidget {
  const _Groupe(this.titre, this.champs);

  final String titre;
  final List<Widget> champs;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Espace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(titre, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: Espace.m),
          LayoutBuilder(
            builder: (context, contraintes) {
              final largeur = contraintes.maxWidth >= 520
                  ? (contraintes.maxWidth - Espace.m) / 2
                  : contraintes.maxWidth;
              return Wrap(
                spacing: Espace.m,
                runSpacing: Espace.m,
                children: [
                  for (final champ in champs)
                    SizedBox(width: largeur, child: champ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
