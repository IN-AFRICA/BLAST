import 'dart:typed_data';

import 'package:blast/core/texte.dart';
import 'package:blast/features/administration/journal.dart';
import 'package:blast/features/campagnes/campagne.dart';
import 'package:blast/features/contacts/contact.dart';
import 'package:blast/features/contacts/contacts_repository.dart';
import 'package:blast/features/contacts/historique.dart';
import 'package:blast/features/contacts/import/import_contacts.dart';

import 'campagnes_fictives.dart';
import 'export_csv.dart';
import 'journal_fictif.dart';

/// Contacts inventés, toujours les mêmes d’un lancement à l’autre. Les
/// adresses finissent par .example, un domaine réservé qui n’existe pas.
class ContactsFictifs implements ContactsRepository {
  ContactsFictifs([this._journal]);

  final JournalFictif? _journal;

  final List<Contact> _contacts = List.generate(64, _contact);

  /// Pour les segments fictifs, qui comptent sur les mêmes contacts.
  List<Contact> get tous => List.unmodifiable(_contacts);

  /// Liste de suppression : adresses à ne plus solliciter, même sans fiche.
  final Map<String, StatutContact> _suppressions = {};

  int _dernierId = 64;

  /// Donné par les campagnes fictives.
  List<(Campagne, Envoi)> Function(String id) envoisDe = (_) => const [];

  static const _delai = Duration(milliseconds: 300);

  List<Contact> _filtrer(FiltreContacts filtre) {
    final mots = simplifier(filtre.recherche).split(RegExp(r'\s+'));
    return [
      for (final c in _contacts)
        if ((filtre.statut == null || c.statut == filtre.statut) &&
            (filtre.consentement == null ||
                c.etatConsentement == filtre.consentement) &&
            (filtre.secteur == null || c.secteur == filtre.secteur) &&
            (filtre.ville == null || c.ville == filtre.ville) &&
            (filtre.tag == null || c.tags.contains(filtre.tag)) &&
            mots.every(
              simplifier('${c.prenom} ${c.nom} ${c.email} ${c.entreprise}')
                  .contains,
            ))
          c,
    ];
  }

  @override
  Future<PageContacts> chercher(FiltreContacts filtre) async {
    await Future<void>.delayed(_delai);
    final trouves = _filtrer(filtre);
    const parPage = ContactsRepository.parPage;
    return (
      contacts: trouves.skip(filtre.page * parPage).take(parPage).toList(),
      total: trouves.length,
    );
  }

  @override
  Future<Contact?> trouver(String id) async {
    await Future<void>.delayed(_delai);
    return _contacts.where((c) => c.id == id).firstOrNull;
  }

  @override
  Future<ChoixFiltres> choixFiltres() async {
    List<String> uniques(Iterable<String> valeurs) =>
        valeurs.where((v) => v.isNotEmpty).toSet().toList()
          ..sort((a, b) => simplifier(a).compareTo(simplifier(b)));
    return (
      secteurs: uniques(_contacts.map((c) => c.secteur)),
      tailles: uniques(_contacts.map((c) => c.taille)),
      categories: uniques(_contacts.map((c) => c.categorie)),
      villes: uniques(_contacts.map((c) => c.ville)),
      provinces: uniques(_contacts.map((c) => c.province)),
      pays: uniques(_contacts.map((c) => c.pays)),
      tags: uniques(_contacts.expand((c) => c.tags)),
    );
  }

  @override
  Future<Contact> enregistrer(Contact contact) async {
    await Future<void>.delayed(_delai);
    if (_contacts.any((c) => c.email == contact.email && c.id != contact.id)) {
      throw const AdresseDejaUtilisee();
    }
    _journal?.noter(ActionAudit.contactEnregistre, contact.email);
    final index = _contacts.indexWhere((c) => c.id == contact.id);
    if (index < 0) {
      if (contact.id.isNotEmpty) throw Exception('Contact supprimé');
      final nouveau = contact
          .avecStatut(
            _suppressions[contact.email] ?? StatutContact.actif,
            id: '${++_dernierId}',
          )
          .aConfirmer();
      _contacts.insert(0, nouveau);
      return nouveau;
    }
    final ancien = _contacts[index];
    var statut = ancien.statut;
    if (contact.email != ancien.email) {
      _bloquer(ancien);
      // Un rebond concerne l’adresse ; un refus concerne la personne.
      if (statut == StatutContact.rebond) statut = StatutContact.actif;
      if (statut == StatutContact.actif) {
        statut = _suppressions[contact.email] ?? statut;
      }
    }
    if (contact.email != ancien.email || ancien.confirmeLe == null) {
      return _contacts[index] = contact.avecStatut(statut).aConfirmer();
    }
    return _contacts[index] = contact.avecStatut(
      statut,
      confirmeLe: ancien.confirmeLe,
    );
  }

  @override
  Future<void> supprimer(String id) async {
    await Future<void>.delayed(_delai);
    for (final contact in _contacts.where((c) => c.id == id)) {
      _bloquer(contact);
      _journal?.noter(ActionAudit.contactSupprime, contact.email);
    }
    _contacts.removeWhere((c) => c.id == id);
  }

  @override
  Future<Historique> historique(String id, int page) async {
    await Future<void>.delayed(_delai);
    final envois = envoisDe(id);
    final evenements = <Evenement>[
      for (final (campagne, envoi) in envois)
        for (final (type, vrai, minutes, detail) in [
          (TypeEvenement.desabonne, envoi.desabonne, 55, ''),
          (
            TypeEvenement.clique,
            envoi.clique,
            49,
            'https://www.example.com/actualites',
          ),
          (TypeEvenement.ouvert, envoi.ouvert, 47, ''),
          (TypeEvenement.rebond, envoi.etat == EtatEnvoi.rebond, 1, '550'),
          (TypeEvenement.envoye, envoi.etat == EtatEnvoi.envoye, 0, ''),
        ])
          if (vrai)
            (
              type: type,
              date: campagne.lanceeLe!.add(Duration(minutes: minutes)),
              campagneId: campagne.id,
              campagne: campagne.nom,
              detail: detail,
            ),
    ];
    const parPage = ContactsRepository.parPage;
    return (
      evenements: evenements.skip(page * parPage).take(parPage).toList(),
      total: evenements.length,
      bilan: CampagnesFictives.bilan(envois.map((e) => e.$2)),
    );
  }

  @override
  Future<void> desabonner(String id) async {
    await Future<void>.delayed(_delai);
    final index = _contacts.indexWhere((c) => c.id == id);
    if (index < 0) throw Exception('Contact supprimé');
    _desabonner(index);
    _journal?.noter(ActionAudit.contactDesabonne, _contacts[index].email);
  }

  @override
  Future<void> demanderConfirmation(String id) async {
    await Future<void>.delayed(_delai);
    final index = _contacts.indexWhere((c) => c.id == id);
    if (!_contacts[index].peutRedemander) throw Exception('Trop tôt');
    _contacts[index] = _contacts[index].aConfirmer();
    _journal?.noter(ActionAudit.confirmationDemandee, _contacts[index].email);
  }

  @override
  Future<void> dispenserDeConfirmation(String id) async {
    await Future<void>.delayed(_delai);
    final index = _contacts.indexWhere((c) => c.id == id);
    final contact = _contacts[index];
    final preuve = contact.consentement!;
    if (contact.etatConsentement != EtatConsentement.aConfirmer ||
        preuve.base != BaseLegale.consentement) {
      throw Exception('Impossible');
    }
    _contacts[index] = contact.avecStatut(
      contact.statut,
      consentement: Consentement(
        date: preuve.date,
        canal: preuve.canal,
        texte: preuve.texte,
        sansConfirmation: true,
      ),
      demandePrevue: false,
    );
    _journal?.noter(ActionAudit.contactEnregistre, contact.email);
  }

  /// Pour les campagnes fictives : ce que le serveur mail remonte.
  void signaler(String id, StatutContact statut) {
    final index = _contacts.indexWhere((c) => c.id == id);
    if (index < 0) return;
    if (statut == StatutContact.desabonne) {
      _desabonner(index);
    } else {
      _contacts[index] = _contacts[index].avecStatut(statut);
    }
  }

  void _desabonner(int index) {
    final contact = _contacts[index];
    _contacts[index] = contact.avecStatut(
      StatutContact.desabonne,
      consentement: switch (contact.consentement) {
        null => null,
        final c => Consentement(
          base: c.base,
          date: c.date,
          canal: c.canal,
          texte: c.texte,
          sansConfirmation: c.sansConfirmation,
          retrait: c.retrait ?? DateTime.now(),
        ),
      },
    );
  }

  @override
  Future<({List<AdresseBloquee> adresses, int total})> adressesBloquees(
    int page,
  ) async {
    await Future<void>.delayed(_delai);
    final toutes = {
      ..._suppressions,
      for (final c in _contacts)
        if (c.statut != StatutContact.actif) c.email: c.statut,
    };
    return (
      adresses: [
        for (final e
            in toutes.entries
                .skip(page * ContactsRepository.parPage)
                .take(ContactsRepository.parPage))
          (email: e.key, raison: e.value),
      ],
      total: toutes.length,
    );
  }

  @override
  Future<void> bloquer(String email) async {
    await Future<void>.delayed(_delai);
    final index = _contacts.indexWhere((c) => c.email == email);
    if (index < 0) {
      _suppressions.putIfAbsent(email, () => StatutContact.desabonne);
    } else if (_contacts[index].statut == StatutContact.actif) {
      _desabonner(index);
    }
    _journal?.noter(ActionAudit.adresseBloquee, email);
  }

  @override
  Future<Uint8List> exporter(FiltreContacts filtre) async {
    await Future<void>.delayed(_delai);
    final trouves = _filtrer(filtre);
    _journal?.noter(ActionAudit.contactsExportes, '${trouves.length}');
    return contactsEnCsv(trouves);
  }

  void _bloquer(Contact contact) {
    if (contact.statut != StatutContact.actif) {
      _suppressions[contact.email] = contact.statut;
    }
  }

  @override
  Future<RapportImport> importer(
    DemandeImport demande, {
    required bool simulation,
  }) async {
    await Future<void>.delayed(_delai);
    final connus = {for (final c in _contacts) c.email.toLowerCase()};
    final vus = <String>{};
    final nouveaux = <Contact>[];
    final rejets = <LigneRejetee>[];

    for (final ligne in demande.tableau.lignes) {
      String valeur(ChampImport champ) {
        final colonne = demande.correspondance[champ];
        if (colonne == null) return '';
        return ligne.cellules.elementAtOrNull(colonne) ?? '';
      }

      final email = valeur(ChampImport.email).toLowerCase();
      final raison = switch (email) {
        '' => RaisonRejet.emailManquant,
        _ when !emailValide(email) => RaisonRejet.emailInvalide,
        _ when !vus.add(email) => RaisonRejet.doublon,
        _ when connus.contains(email) => RaisonRejet.dejaPresent,
        _ => null,
      };
      if (raison != null) {
        rejets.add((numero: ligne.numero, email: email, raison: raison));
        continue;
      }
      nouveaux.add(
        Contact(
          id: '${_dernierId + nouveaux.length + 1}',
          email: email,
          prenom: valeur(ChampImport.prenom),
          nom: valeur(ChampImport.nom),
          entreprise: valeur(ChampImport.entreprise),
          poste: valeur(ChampImport.poste),
          secteur: valeur(ChampImport.secteur),
          taille: valeur(ChampImport.taille),
          categorie: valeur(ChampImport.categorie),
          ville: valeur(ChampImport.ville),
          province: valeur(ChampImport.province),
          pays: valeur(ChampImport.pays),
          tags: {
            for (final tag in valeur(ChampImport.tags).split(RegExp('[,;|]')))
              if (tag.trim().isNotEmpty) tag.trim(),
          }.toList(),
          statut: _suppressions[email] ?? StatutContact.actif,
          consentement: demande.consentement,
          demandePrevue: true,
        ),
      );
    }
    // Les derniers ajoutés en tête de liste.
    if (!simulation) {
      _contacts.insertAll(0, nouveaux);
      _dernierId += nouveaux.length;
      _journal?.noter(ActionAudit.contactsImportes, '${nouveaux.length}');
    }
    return RapportImport(
      nouveaux: nouveaux.length,
      apercu: nouveaux.take(5).toList(),
      rejets: rejets,
    );
  }
}

extension on Contact {
  Contact avecStatut(
    StatutContact statut, {
    String? id,
    Consentement? consentement,
    DateTime? confirmeLe,
    bool? demandePrevue,
  }) => Contact(
    id: id ?? this.id,
    email: email,
    prenom: prenom,
    nom: nom,
    entreprise: entreprise,
    poste: poste,
    secteur: secteur,
    taille: taille,
    categorie: categorie,
    pays: pays,
    province: province,
    ville: ville,
    tags: tags,
    statut: statut,
    consentement: consentement ?? this.consentement,
    confirmeLe: demandePrevue == null ? confirmeLe ?? this.confirmeLe : null,
    demandeLe: demandeLe,
    demandePrevue: demandePrevue ?? this.demandePrevue,
  );

  Contact aConfirmer() => avecStatut(statut, demandePrevue: true);
}

const _prenoms = [
  'Aline', 'Benoît', 'Chantal', 'David', 'Esther', 'Fabrice', 'Grâce', //
  'Hélène', 'Isaac', 'Joëlle', 'Kevin', 'Laetitia', 'Moïse', 'Nadine',
  'Olivier', 'Patricia',
];

const _noms = [
  'Banza', 'Ilunga', 'Kabeya', 'Kalala', 'Kasongo', 'Lukusa', 'Mbuyi', //
  'Mukendi', 'Mutombo', 'Ngoy', 'Tshibanda', 'Mwamba', 'Kapinga',
];

const _entreprises = [
  (
    nom: 'Mines du Plateau',
    domaine: 'minesduplateau',
    secteur: 'Mines',
    taille: '201 à 500',
  ),
  (
    nom: 'Kivu Agro',
    domaine: 'kivuagro',
    secteur: 'Agriculture',
    taille: '11 à 50',
  ),
  (
    nom: 'Clinique des Palmiers',
    domaine: 'palmiers',
    secteur: 'Santé',
    taille: '51 à 200',
  ),
  (
    nom: 'Transports Lualaba',
    domaine: 'translualaba',
    secteur: 'Transport',
    taille: '51 à 200',
  ),
  (
    nom: 'École Horizon',
    domaine: 'ecolehorizon',
    secteur: 'Éducation',
    taille: '11 à 50',
  ),
  (
    nom: 'Solidarité Katanga',
    domaine: 'solidaritekatanga',
    secteur: 'ONG',
    taille: '1 à 10',
  ),
];

const _lieux = [
  (pays: 'RD Congo', province: 'Haut-Katanga', ville: 'Lubumbashi'),
  (pays: 'RD Congo', province: 'Lualaba', ville: 'Kolwezi'),
  (pays: 'RD Congo', province: 'Kinshasa', ville: 'Kinshasa'),
  (pays: 'RD Congo', province: 'Haut-Katanga', ville: 'Likasi'),
  (pays: 'RD Congo', province: 'Nord-Kivu', ville: 'Goma'),
];

const _postes = [
  'Direction générale',
  'Responsable des achats',
  'Communication',
  'Ressources humaines',
  'Informatique',
  'Comptabilité',
  'Logistique',
];

const _categories = ['Client', 'Prospect', 'Partenaire'];

const _tags = ['Formation', 'Événements', 'Numérique', 'Sécurité', 'Emploi'];

Contact _contact(int i) {
  final prenom = _prenoms[i % _prenoms.length];
  final nom = _noms[i % _noms.length];
  final entreprise = _entreprises[i % _entreprises.length];
  final lieu = _lieux[i % _lieux.length];
  final statut = switch (i % 16) {
    5 => StatutContact.desabonne,
    9 => StatutContact.rebond,
    14 => StatutContact.plainte,
    _ => StatutContact.actif,
  };
  final date = DateTime(2026, 1 + i % 10, 1 + i % 28);
  final consentement = i % 7 == 3
      ? null
      : Consentement(
          date: date,
          canal: const ['Formulaire du site', 'Salon', 'Contrat'][i % 3],
          texte: 'J’accepte de recevoir les nouvelles d’IN AFRICA par e-mail.',
          retrait: statut == StatutContact.desabonne
              ? date.add(const Duration(days: 40))
              : null,
        );
  return Contact(
    id: '${i + 1}',
    prenom: prenom,
    nom: nom,
    email: '${simplifier('$prenom.$nom')}@${entreprise.domaine}.example',
    entreprise: entreprise.nom,
    secteur: entreprise.secteur,
    taille: entreprise.taille,
    poste: _postes[i % _postes.length],
    categorie: _categories[i % _categories.length],
    pays: lieu.pays,
    province: lieu.province,
    ville: lieu.ville,
    tags: {_tags[i % 5], if (i.isEven) _tags[(i ~/ 2 + 1) % 5]}.toList(),
    statut: statut,
    consentement: consentement,
    confirmeLe: i == 50 ? null : date,
    demandeLe: i == 50 ? DateTime.now().subtract(_ilYa) : null,
  );
}

const _ilYa = Duration(days: 2);
