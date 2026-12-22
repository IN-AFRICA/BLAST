import 'contact.dart';
import 'contacts_repository.dart';

/// Contacts inventés, toujours les mêmes d’un lancement à l’autre. Les
/// adresses finissent par .example, un domaine réservé qui n’existe pas.
class ContactsFictifs implements ContactsRepository {
  const ContactsFictifs();

  static const _delai = Duration(milliseconds: 300);

  @override
  Future<PageContacts> chercher(FiltreContacts filtre) async {
    await Future<void>.delayed(_delai);
    final mots = _simplifier(filtre.recherche).split(RegExp(r'\s+'));
    final trouves = [
      for (final c in _contacts)
        if ((filtre.statut == null || c.statut == filtre.statut) &&
            (filtre.consentement == null ||
                c.etatConsentement == filtre.consentement) &&
            (filtre.secteur == null || c.secteur == filtre.secteur) &&
            (filtre.ville == null || c.ville == filtre.ville) &&
            (filtre.tag == null || c.tags.contains(filtre.tag)) &&
            mots.every(
              _simplifier('${c.nom} ${c.email} ${c.entreprise}').contains,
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
        valeurs.toSet().toList()..sort();
    return (
      secteurs: uniques(_contacts.map((c) => c.secteur)),
      villes: uniques(_contacts.map((c) => c.ville)),
      tags: uniques(_contacts.expand((c) => c.tags)),
    );
  }
}

/// Minuscules sans accents, pour que « helene » trouve « Hélène ».
String _simplifier(String texte) {
  const accents = {
    'à': 'a',
    'â': 'a',
    'ç': 'c',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'î': 'i',
    'ï': 'i',
    'ô': 'o',
    'ù': 'u',
    'û': 'u',
  };
  return texte
      .trim()
      .toLowerCase()
      .split('')
      .map((lettre) => accents[lettre] ?? lettre)
      .join();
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

final _contacts = List.generate(64, _contact);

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
    email: '${_simplifier('$prenom.$nom')}@${entreprise.domaine}.example',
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
