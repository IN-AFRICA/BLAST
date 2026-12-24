import 'dart:typed_data';

import '../../core/api/api.dart';
import '../campagnes/campagnes_api.dart';
import 'contact.dart';
import 'contacts_repository.dart';
import 'historique.dart';
import 'import/import_contacts.dart';
import 'import/lecture_fichier.dart';

class ContactsApi implements ContactsRepository {
  const ContactsApi(this._api);

  final Api _api;

  @override
  Future<PageContacts> chercher(FiltreContacts filtre) async {
    final json = await _api.get('contacts', {
      ..._criteres(filtre),
      'page': filtre.page,
    }) as Json;
    return (
      total: json['total'] as int,
      contacts: [for (final Json c in json['resultats']) _lire(c)],
    );
  }

  @override
  Future<Contact?> trouver(String id) async {
    final json = await _api.trouver('contacts', id);
    return json == null ? null : _lire(json);
  }

  @override
  Future<ChoixFiltres> choixFiltres() async {
    final json = await _api.get('contacts/filters') as Json;
    List<String> valeurs(String cle) => List<String>.from(json[cle] as List);
    return (
      secteurs: valeurs('secteurs'),
      tailles: valeurs('tailles'),
      categories: valeurs('categories'),
      villes: valeurs('villes'),
      provinces: valeurs('provinces'),
      pays: valeurs('pays'),
      tags: valeurs('tags'),
    );
  }

  @override
  Future<Contact> enregistrer(Contact contact) async {
    final corps = _ecrire(contact);
    final reponse =
        await (contact.id.isEmpty
                ? _api.post('contacts', corps)
                : _api.put('contacts/${contact.id}', corps))
            .siRefus(const {'adresseDejaUtilisee': AdresseDejaUtilisee()});
    return _lire(reponse as Json);
  }

  @override
  Future<void> supprimer(String id) => _api.delete('contacts/$id');

  @override
  Future<Historique> historique(String id, int page) async {
    final json = await _api.get('contacts/$id/history', {'page': page}) as Json;
    return (
      total: json['total'] as int,
      bilan: lireBilan(json['bilan'] as Json),
      evenements: [
        for (final Json e in json['resultats'])
          (
            type: TypeEvenement.values.byName(e['type'] as String),
            date: lireDate(e['date'])!,
            campagneId: e['campagne_id'] as String,
            campagne: e['campagne'] as String,
            detail: e['detail'] as String,
          ),
      ],
    );
  }

  @override
  Future<void> desabonner(String id) => _api.post('contacts/$id/unsubscribe');

  @override
  Future<void> demanderConfirmation(String id) =>
      _api.post('contacts/$id/confirmation');

  @override
  Future<void> dispenserDeConfirmation(String id) =>
      _api.delete('contacts/$id/confirmation');

  @override
  Future<({List<AdresseBloquee> adresses, int total})> adressesBloquees(
    int page,
  ) async {
    final json = await _api.get('suppressions', {'page': page}) as Json;
    return (
      total: json['total'] as int,
      adresses: [
        for (final Json a in json['resultats'])
          (
            email: a['email'] as String,
            raison: StatutContact.values.byName(a['raison'] as String),
          ),
      ],
    );
  }

  @override
  Future<void> bloquer(String email) =>
      _api.post('suppressions', {'email': email});

  @override
  Future<Uint8List> exporter(FiltreContacts filtre) =>
      _api.telecharger('contacts/export', _criteres(filtre));

  @override
  Future<RapportImport> importer(
    DemandeImport demande, {
    required bool simulation,
  }) async {
    final json = await _api.post('contacts/import', {
      'lignes': [
        for (final ligne in demande.tableau.lignes)
          _ligne(ligne, demande.correspondance),
      ],
      'consentement': _ecrireConsentement(demande.consentement),
      'simulation': simulation,
    }, const Duration(minutes: 2)) as Json;
    return RapportImport(
      nouveaux: json['nouveaux'] as int,
      apercu: [for (final Json c in json['apercu']) _lire(c)],
      rejets: [
        for (final Json r in json['rejets'])
          (
            numero: r['numero'] as int,
            email: r['email'] as String,
            raison: RaisonRejet.values.byName(r['raison'] as String),
          ),
      ],
    );
  }
}

Json _criteres(FiltreContacts filtre) => {
  'recherche': filtre.recherche,
  'statut': filtre.statut?.name,
  'consentement': filtre.consentement?.name,
  'secteur': filtre.secteur,
  'ville': filtre.ville,
  'tag': filtre.tag,
};

Json _ligne(LigneTableau ligne, Correspondance correspondance) => {
  'numero': ligne.numero,
  // Une adresse manquante est signalée dans le rapport.
  'email': '',
  for (final MapEntry(key: champ, value: colonne) in correspondance.entries)
    champ.name: switch (ligne.cellules.elementAtOrNull(colonne) ?? '') {
      final texte when champ == ChampImport.tags => [
        for (final tag in texte.split(RegExp('[,;|]')))
          if (tag.trim().isNotEmpty) tag.trim(),
      ],
      final texte => texte,
    },
};

Contact _lire(Json json) => Contact(
  id: json['id'] as String,
  email: json['email'] as String,
  prenom: json['prenom'] as String,
  nom: json['nom'] as String,
  entreprise: json['entreprise'] as String,
  poste: json['poste'] as String,
  secteur: json['secteur'] as String,
  taille: json['taille'] as String,
  categorie: json['categorie'] as String,
  pays: json['pays'] as String,
  province: json['province'] as String,
  ville: json['ville'] as String,
  tags: List<String>.from(json['tags'] as List),
  statut: StatutContact.values.byName(json['statut'] as String),
  consentement: switch (json['consentement']) {
    final Json c => Consentement(
      base: BaseLegale.values.byName(c['base'] as String),
      date: lireDate(c['date'])!,
      canal: c['canal'] as String,
      texte: c['texte'] as String,
      sansConfirmation: c['sans_confirmation'] as bool? ?? false,
      retrait: lireDate(c['retrait']),
    ),
    _ => null,
  },
  confirmeLe: lireDate(json['confirme_le']),
  demandeLe: lireDate(json['confirmation_demandee_le']),
  demandePrevue: json['confirmation_prevue_le'] != null,
);

Json _ecrire(Contact c) => {
  'email': c.email,
  'prenom': c.prenom,
  'nom': c.nom,
  'entreprise': c.entreprise,
  'poste': c.poste,
  'secteur': c.secteur,
  'taille': c.taille,
  'categorie': c.categorie,
  'pays': c.pays,
  'province': c.province,
  'ville': c.ville,
  'tags': c.tags,
  'consentement': _ecrireConsentement(c.consentement),
};

Json? _ecrireConsentement(Consentement? c) => c == null
    ? null
    : {
        'base': c.base.name,
        'date': ecrireJour(c.date),
        'canal': c.canal,
        'texte': c.texte,
        'sans_confirmation': c.sansConfirmation,
      };
