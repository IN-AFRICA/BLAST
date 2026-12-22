import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/routes.dart';
import '../../../core/theme/brand_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../contact.dart';
import '../contact_libelles.dart';
import '../contacts_repository.dart';
import 'choix_fichier.dart';
import 'import_contacts.dart';
import 'lecture_fichier.dart';

enum _Etape { fichier, colonnes, consentement, verification, termine }

/// Import de contacts : fichier, colonnes, consentement, vérification.
///
/// Rien n’est écrit avant la dernière étape, qui montre d’abord le rapport
/// d’une simulation.
class ImportPage extends ConsumerStatefulWidget {
  const ImportPage({super.key});

  @override
  ConsumerState<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends ConsumerState<ImportPage> {
  _Etape _etape = _Etape.fichier;
  bool _enCours = false;
  String? _erreur;

  String _nomFichier = '';
  Tableau _tableau = const Tableau(entetes: [], lignes: []);
  Correspondance _colonnes = {};
  RapportImport? _rapport;

  final _formConsentement = GlobalKey<FormState>();
  final _canal = TextEditingController();
  final _texte = TextEditingController();
  bool _consenti = false;
  DateTime? _date;

  @override
  void dispose() {
    _canal.dispose();
    _texte.dispose();
    super.dispose();
  }

  void _aller(_Etape etape) => setState(() {
    _etape = etape;
    _erreur = null;
  });

  void _recommencer() => setState(() {
    _etape = _Etape.fichier;
    _erreur = null;
    _rapport = null;
    // La preuve d’un fichier ne vaut pas pour le suivant.
    _consenti = false;
    _date = null;
    _canal.clear();
    _texte.clear();
  });

  Future<void> _choisirFichier() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    String? erreur;
    try {
      final fichier = await ref.read(choisirFichierProvider)();
      if (fichier != null) {
        final tableau = lireFichier(fichier.octets);
        _nomFichier = fichier.nom;
        _tableau = tableau;
        _colonnes = devinerCorrespondance(tableau);
        _etape = _Etape.colonnes;
      }
    } on FichierRefuse catch (refus) {
      erreur = switch (refus.erreur) {
        ErreurFichier.tropGros => l10n.fichierTropGros(
          tailleMaxFichier ~/ (1024 * 1024),
        ),
        ErreurFichier.tropDeLignes => l10n.fichierTropDeLignes(
          lignesMaxFichier,
        ),
        ErreurFichier.vide => l10n.fichierVide,
        ErreurFichier.ancienExcel => l10n.fichierAncienExcel,
        ErreurFichier.illisible => l10n.fichierIllisible,
      };
    } on Exception {
      erreur = l10n.fichierIllisible;
    }
    if (!mounted) return;
    setState(() {
      _enCours = false;
      _erreur = erreur;
    });
  }

  Future<void> _envoyer({required bool simulation}) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    String? erreur;
    try {
      _rapport = await ref
          .read(contactsRepositoryProvider)
          .importer(
            DemandeImport(
              tableau: _tableau,
              correspondance: _colonnes,
              consentement: _consenti
                  ? Consentement(
                      date: _date!,
                      canal: _canal.text.trim(),
                      texte: _texte.text.trim(),
                    )
                  : null,
            ),
            simulation: simulation,
          );
      _etape = simulation ? _Etape.verification : _Etape.termine;
      if (!simulation && mounted) {
        ref.invalidate(contactsProvider);
        ref.invalidate(choixFiltresProvider);
      }
    } on Exception {
      erreur = l10n.importImpossible;
    }
    if (!mounted) return;
    setState(() {
      _enCours = false;
      _erreur = erreur;
    });
  }

  void _verifier() {
    if (_consenti && !_formConsentement.currentState!.validate()) return;
    _envoyer(simulation: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final rapport = _rapport;

    final (titre, contenu, boutons) = switch (_etape) {
      _Etape.fichier => (
        l10n.importFichierTitre,
        _Fichier(),
        [
          FilledButton.icon(
            onPressed: _enCours ? null : _choisirFichier,
            icon: const Icon(Icons.upload_file, size: 20),
            label: Text(l10n.choisirFichier),
          ),
        ],
      ),
      _Etape.colonnes => (
        l10n.importColonnesTitre,
        _Colonnes(
          // Un autre fichier repart de listes neuves.
          key: ObjectKey(_tableau),
          nomFichier: _nomFichier,
          tableau: _tableau,
          colonnes: _colonnes,
          onChoisir: (champ, colonne) => setState(() {
            if (colonne == null) {
              _colonnes.remove(champ);
            } else {
              _colonnes[champ] = colonne;
            }
          }),
        ),
        [
          _retour(_Etape.fichier),
          FilledButton(
            onPressed: _colonnes.containsKey(ChampImport.email)
                ? () => _aller(_Etape.consentement)
                : null,
            child: Text(l10n.continuer),
          ),
        ],
      ),
      _Etape.consentement => (
        l10n.importConsentementTitre,
        _consentement(l10n, text),
        [
          _retour(_Etape.colonnes),
          FilledButton(
            onPressed: _enCours ? null : _verifier,
            child: Text(l10n.verifier),
          ),
        ],
      ),
      _Etape.verification => (
        l10n.importVerificationTitre,
        _Rapport(rapport!, consenti: _consenti),
        [
          _retour(_Etape.consentement),
          FilledButton(
            onPressed: _enCours || rapport.nouveaux == 0
                ? null
                : () => _envoyer(simulation: false),
            child: Text(l10n.importerNombre(rapport.nouveaux)),
          ),
        ],
      ),
      _Etape.termine => (
        l10n.importTermine(rapport!.nouveaux),
        Text(
          _consenti ? l10n.importAvecConsentement : l10n.importSansConsentement,
          style: text.bodyMedium,
        ),
        [
          FilledButton.tonal(
            onPressed: _recommencer,
            child: Text(l10n.importerAutreFichier),
          ),
          FilledButton(
            onPressed: () => context.go(Routes.contacts),
            child: Text(l10n.voirContacts),
          ),
        ],
      ),
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.importerContacts)),
      body: Column(
        children: [
          SizedBox(
            height: 2,
            child: _enCours ? const LinearProgressIndicator() : null,
          ),
          Expanded(
            child: SingleChildScrollView(
              // Chaque étape s’ouvre en haut.
              key: ValueKey(_etape),
              padding: const EdgeInsets.all(Espace.l),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: Largeur.texte),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_etape != _Etape.termine)
                        Text(
                          l10n.etapeSur(
                            _etape.index + 1,
                            _Etape.values.length - 1,
                          ),
                          style: text.bodySmall,
                        ),
                      const SizedBox(height: Espace.xxs),
                      Text(titre, style: text.headlineSmall),
                      const SizedBox(height: Espace.l),
                      contenu,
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
                        children: boutons,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _retour(_Etape etape) => FilledButton.tonal(
    onPressed: _enCours ? null : () => _aller(etape),
    child: Text(AppLocalizations.of(context).retour),
  );

  Widget _consentement(AppLocalizations l10n, TextTheme text) {
    String? obligatoire(String? valeur) =>
        (valeur ?? '').trim().isEmpty ? l10n.champObligatoire : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Espace.xs),
            child: RadioGroup<bool>(
              groupValue: _consenti,
              onChanged: (valeur) => setState(() => _consenti = valeur!),
              child: Column(
                children: [
                  RadioListTile(
                    value: false,
                    title: Text(l10n.consentementNon),
                    subtitle: Text(l10n.consentementNonDetail),
                  ),
                  RadioListTile(
                    value: true,
                    title: Text(l10n.consentementOui),
                    subtitle: Text(l10n.consentementOuiDetail),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_consenti) ...[
          const SizedBox(height: Espace.l),
          Form(
            key: _formConsentement,
            child: Column(
              children: [
                FormField<DateTime>(
                  initialValue: _date,
                  validator: (_) =>
                      _date == null ? l10n.champObligatoire : null,
                  builder: (champ) => InkWell(
                    borderRadius: BorderRadius.circular(Rayon.champ),
                    onTap: () async {
                      final aujourdhui = DateTime.now();
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _date ?? aujourdhui,
                        firstDate: DateTime(2000),
                        lastDate: aujourdhui,
                      );
                      if (date == null || !mounted) return;
                      setState(() => _date = date);
                      champ.didChange(date);
                    },
                    child: InputDecorator(
                      isEmpty: _date == null,
                      decoration: InputDecoration(
                        labelText: l10n.dateConsentement,
                        errorText: champ.errorText,
                        suffixIcon: const Icon(Icons.calendar_today_outlined),
                      ),
                      child: _date == null
                          ? null
                          : Text(
                              MaterialLocalizations.of(context)
                                  .formatShortDate(_date!),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: Espace.m),
                TextFormField(
                  controller: _canal,
                  validator: obligatoire,
                  decoration: InputDecoration(
                    labelText: l10n.canal,
                    helperText: l10n.canalAide,
                  ),
                ),
                const SizedBox(height: Espace.m),
                TextFormField(
                  controller: _texte,
                  validator: obligatoire,
                  minLines: 2,
                  maxLines: 5,
                  decoration: InputDecoration(labelText: l10n.texteAccepte),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Fichier extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espace.s,
      children: [
        Text(l10n.importFichierAide, style: text.bodyMedium),
        Text(
          l10n.importFichierLimites(
            tailleMaxFichier ~/ (1024 * 1024),
            lignesMaxFichier,
          ),
          style: text.bodySmall,
        ),
      ],
    );
  }
}

class _Colonnes extends StatelessWidget {
  const _Colonnes({
    super.key,
    required this.nomFichier,
    required this.tableau,
    required this.colonnes,
    required this.onChoisir,
  });

  final String nomFichier;
  final Tableau tableau;
  final Correspondance colonnes;
  final void Function(ChampImport champ, int? colonne) onChoisir;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    Widget choix(ChampImport champ) {
      final colonne = colonnes[champ];
      final exemple = colonne == null ? '' : tableau.exemple(colonne);
      return DropdownButtonFormField<int?>(
        initialValue: colonne,
        isExpanded: true,
        style: text.bodyMedium,
        decoration: InputDecoration(
          labelText: champ.libelle(l10n),
          helperText: exemple.isEmpty ? ' ' : l10n.exemple(exemple),
          helperMaxLines: 1,
          errorText: champ == ChampImport.email && colonne == null
              ? l10n.colonneEmailObligatoire
              : null,
        ),
        items: [
          DropdownMenuItem(value: null, child: Text(l10n.nePasImporter)),
          for (final (i, entete) in tableau.entetes.indexed)
            DropdownMenuItem(
              value: i,
              child: Text(
                entete.isEmpty ? l10n.colonneNumero(i + 1) : entete,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: (valeur) => onChoisir(champ, valeur),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.fichierLu(nomFichier, tableau.lignes.length),
          style: text.titleMedium,
        ),
        const SizedBox(height: Espace.xxs),
        Text(l10n.importColonnesAide, style: text.bodySmall),
        const SizedBox(height: Espace.l),
        LayoutBuilder(
          builder: (context, contraintes) {
            final deux = contraintes.maxWidth >= 520;
            final largeur = deux
                ? (contraintes.maxWidth - Espace.m) / 2
                : contraintes.maxWidth;
            return Wrap(
              spacing: Espace.m,
              runSpacing: Espace.s,
              children: [
                for (final champ in ChampImport.values)
                  SizedBox(width: largeur, child: choix(champ)),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Rapport extends StatelessWidget {
  const _Rapport(this.rapport, {required this.consenti});

  /// Au delà, seul le nombre de lignes restantes s’affiche.
  static const _rejetsAffiches = 50;

  final RapportImport rapport;
  final bool consenti;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final rejets = rapport.rejets;
    final parRaison = {
      for (final raison in RaisonRejet.values)
        raison: rejets.where((r) => r.raison == raison).length,
    };

    Widget compte(int nombre, String libelle) => Padding(
      padding: const EdgeInsets.only(top: Espace.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 72, child: Text('$nombre', style: text.titleMedium)),
          Expanded(child: Text(libelle, style: text.bodyMedium)),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(Espace.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.bilan, style: text.titleLarge),
                compte(rapport.nouveaux, l10n.bilanNouveaux),
                for (final MapEntry(key: raison, value: nombre)
                    in parRaison.entries)
                  if (nombre > 0) compte(nombre, raison.libelle(l10n)),
              ],
            ),
          ),
        ),
        if (!consenti && rapport.nouveaux > 0) ...[
          const SizedBox(height: Espace.m),
          Text(
            l10n.importSansConsentement,
            style: text.bodyMedium!.copyWith(color: BrandColors.cuivre),
          ),
        ],
        if (rapport.apercu.isNotEmpty) ...[
          const SizedBox(height: Espace.l),
          Text(l10n.premiersContacts, style: text.titleLarge),
          const SizedBox(height: Espace.xs),
          for (final contact in rapport.apercu)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Initiales(contact.nomAffiche),
              title: Text(contact.nomAffiche),
              subtitle: Text(
                [
                  contact.email,
                  contact.entreprise,
                  contact.ville,
                ].where((v) => v.isNotEmpty).join(', '),
                style: text.bodySmall,
              ),
            ),
        ],
        if (rejets.isNotEmpty) ...[
          const SizedBox(height: Espace.l),
          Text(l10n.lignesIgnorees, style: text.titleLarge),
          const SizedBox(height: Espace.xs),
          for (final rejet in rejets.take(_rejetsAffiches))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Espace.xxs),
              child: Text(
                rejet.email.isEmpty
                    ? l10n.ligneRejeteeVide(
                        rejet.numero,
                        rejet.raison.libelle(l10n),
                      )
                    : l10n.ligneRejetee(
                        rejet.numero,
                        rejet.email,
                        rejet.raison.libelle(l10n),
                      ),
                style: text.bodySmall!.copyWith(color: BrandColors.encre),
              ),
            ),
          if (rejets.length > _rejetsAffiches)
            Text(
              l10n.autresLignes(rejets.length - _rejetsAffiches),
              style: text.bodySmall,
            ),
        ],
      ],
    );
  }
}

extension on ChampImport {
  String libelle(AppLocalizations l10n) => switch (this) {
    ChampImport.email => l10n.email,
    ChampImport.prenom => l10n.prenom,
    ChampImport.nom => l10n.nom,
    ChampImport.entreprise => l10n.entreprise,
    ChampImport.poste => l10n.poste,
    ChampImport.secteur => l10n.secteur,
    ChampImport.taille => l10n.tailleEntreprise,
    ChampImport.categorie => l10n.categorie,
    ChampImport.ville => l10n.ville,
    ChampImport.province => l10n.province,
    ChampImport.pays => l10n.pays,
    ChampImport.tags => l10n.centresInteret,
  };
}

extension on RaisonRejet {
  String libelle(AppLocalizations l10n) => switch (this) {
    RaisonRejet.emailManquant => l10n.rejetEmailManquant,
    RaisonRejet.emailInvalide => l10n.rejetEmailInvalide,
    RaisonRejet.doublon => l10n.rejetDoublon,
    RaisonRejet.dejaPresent => l10n.rejetDejaPresent,
  };
}
