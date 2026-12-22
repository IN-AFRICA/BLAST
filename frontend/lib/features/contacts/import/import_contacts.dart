import '../../../core/texte.dart';
import '../contact.dart';
import 'lecture_fichier.dart';

/// Informations d’un contact qu’une colonne du fichier peut remplir, avec les
/// titres de colonne reconnus (sans accents, espaces ni ponctuation).
enum ChampImport {
  email([
    'email', 'mail', 'courriel', 'adressemail', 'adresseemail', //
    'adresseelectronique', 'emailaddress',
  ]),
  prenom(['prenom', 'firstname', 'givenname']),
  nom([
    'nom', 'name', 'nomcomplet', 'fullname', 'nomdefamille', 'lastname', //
    'surname',
  ]),
  entreprise(['entreprise', 'societe', 'organisation', 'company']),
  poste(['poste', 'fonction', 'jobtitle', 'title']),
  secteur(['secteur', 'secteurdactivite', 'industry', 'sector']),
  taille(['effectif', 'taille', 'tailleentreprise', 'companysize']),
  categorie(['categorie', 'category']),
  ville(['ville', 'city']),
  province(['province', 'region', 'state']),
  pays(['pays', 'country']),
  tags(['tags', 'centresdinteret', 'centredinteret', 'interets', 'interests']);

  const ChampImport(this.titres);
  final List<String> titres;
}

/// Colonne du fichier (à partir de 0) choisie pour chaque information.
typedef Correspondance = Map<ChampImport, int>;

/// Propose une correspondance d’après les titres, et reconnaît la colonne des
/// adresses à son contenu si son titre ne dit rien.
Correspondance devinerCorrespondance(Tableau tableau) {
  final titres = [
    for (final titre in tableau.entetes)
      simplifier(titre).replaceAll(RegExp('[^a-z0-9]'), ''),
  ];
  final resultat = <ChampImport, int>{};
  for (final champ in ChampImport.values) {
    for (final titre in champ.titres) {
      final colonne = titres.indexOf(titre);
      if (colonne >= 0) {
        resultat[champ] = colonne;
        break;
      }
    }
  }
  if (!resultat.containsKey(ChampImport.email)) {
    for (var i = 0; i < tableau.entetes.length; i++) {
      if (emailValide(tableau.exemple(i))) {
        resultat[ChampImport.email] = i;
        break;
      }
    }
  }
  return resultat;
}

class DemandeImport {
  const DemandeImport({
    required this.tableau,
    required this.correspondance,
    this.consentement,
  });

  final Tableau tableau;
  final Correspondance correspondance;

  /// Preuve valable pour tout le fichier ; null si elle manque, et les
  /// contacts importés ne recevront alors aucune campagne.
  final Consentement? consentement;
}

enum RaisonRejet { emailManquant, emailInvalide, doublon, dejaPresent }

/// Ligne du fichier qui n’est pas importée.
typedef LigneRejetee = ({int numero, String email, RaisonRejet raison});

class RapportImport {
  const RapportImport({
    required this.nouveaux,
    required this.apercu,
    required this.rejets,
  });

  /// Nombre de contacts ajoutés, ou à ajouter pour une simulation.
  final int nouveaux;

  /// Les premiers d’entre eux.
  final List<Contact> apercu;
  final List<LigneRejetee> rejets;
}
