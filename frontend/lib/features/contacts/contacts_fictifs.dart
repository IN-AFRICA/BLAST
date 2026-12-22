import '../../core/texte.dart';
import 'contact.dart';
import 'contacts_repository.dart';
import 'import/import_contacts.dart';

/// Contacts inventés, toujours les mêmes d’un lancement à l’autre. Les
/// adresses finissent par .example, un domaine réservé qui n’existe pas.
class ContactsFictifs implements ContactsRepository {
  ContactsFictifs();

  final List<Contact> _contacts = List.generate(64, _contact);

  static const _delai = Duration(milliseconds: 300);

  @override
  Future<PageContacts> chercher(FiltreContacts filtre) async {
    await Future<void>.delayed(_delai);
    final mots = simplifier(filtre.recherche).split(RegExp(r'\s+'));
    final trouves = [
      for (final c in _contacts)
        if ((filtre.statut == null || c.statut == filtre.statut) &&
            (filtre.consentement == null ||
                c.etatConsentement == filtre.consentement) &&
            (filtre.secteur == null || c.secteur == filtre.secteur) &&
            (filtre.ville == null || c.ville == filtre.ville) &&
            (filtre.tag == null || c.tags.contains(filtre.tag)) &&
            mots.every(
              simplifier('${c.nom} ${c.email} ${c.entreprise}').contains,
            ))
          c,
    ];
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
        valeurs.where((v) => v.isNotEmpty).toSet().toList()..sort();
    return (
      secteurs: uniques(_contacts.map((c) => c.secteur)),
      villes: uniques(_contacts.map((c) => c.ville)),
      tags: uniques(_contacts.expand((c) => c.tags)),
    );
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
          id: '${_contacts.length + nouveaux.length + 1}',
          email: email,
          nom: '${valeur(ChampImport.prenom)} ${valeur(ChampImport.nom)}'
              .trim(),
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
          consentement: demande.consentement,
        ),
      );
    }
    // Les derniers ajoutés en tête de liste.
    if (!simulation) _contacts.insertAll(0, nouveaux);
    return RapportImport(
      nouveaux: nouveaux.length,
      apercu: nouveaux.take(5).toList(),
      rejets: rejets,
    );
  }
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
    nom: '$prenom $nom',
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
  );
}
