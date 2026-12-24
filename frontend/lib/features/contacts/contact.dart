import 'package:flutter/foundation.dart';

/// Statut d’envoi d’un contact, tenu à jour par le serveur.
enum StatutContact { actif, desabonne, rebond, plainte }

enum EtatConsentement {
  recu,

  /// Consentement ou exception notés, mais pas encore confirmés par e-mail.
  aConfirmer,

  /// Pas de consentement, mais une exception justifiée.
  exception,
  manquant,
  retire,
}

/// Ce qui autorise à écrire à une personne (Code du numérique, art. 68 et 69).
enum BaseLegale {
  consentement,

  /// Adresse reçue lors d’une vente ou d’une prestation, offres analogues.
  clientExistant,

  /// Adresse générale d’une personne morale, comme contact@.
  adresseImpersonnelle,
}

/// Preuve du consentement : quand, où et sur quel texte. Pour une exception,
/// [texte] est la justification et [canal] est vide.
@immutable
class Consentement {
  const Consentement({
    this.base = BaseLegale.consentement,
    required this.date,
    required this.canal,
    required this.texte,
    this.sansConfirmation = false,
    this.retrait,
  });

  final BaseLegale base;
  final DateTime date;
  final String canal;

  /// Texte exact accepté par la personne, ou justification.
  final String texte;

  /// La preuve suffit : aucun e-mail ne demande de confirmer.
  final bool sansConfirmation;

  /// Date du retrait, s’il a eu lieu.
  final DateTime? retrait;
}

@immutable
class Contact {
  const Contact({
    required this.id,
    required this.email,
    this.prenom = '',
    required this.nom,
    this.entreprise = '',
    this.poste = '',
    this.secteur = '',
    this.taille = '',
    this.categorie = '',
    this.pays = '',
    this.province = '',
    this.ville = '',
    this.tags = const [],
    this.statut = StatutContact.actif,
    this.consentement,
    this.confirmeLe,
    this.demandeLe,
    this.demandePrevue = false,
  });

  static const delaiRappel = Duration(days: 1);

  final String id;
  final String email;
  final String prenom;
  final String nom;

  // Une information inconnue est une chaîne vide.
  final String entreprise;
  final String poste;
  final String secteur;
  final String taille;
  final String categorie;
  final String pays;
  final String province;
  final String ville;

  /// Centres d’intérêt.
  final List<String> tags;
  final StatutContact statut;
  final Consentement? consentement;

  /// Quand la personne a confirmé son inscription depuis cette adresse.
  final DateTime? confirmeLe;

  /// Dernière demande de confirmation partie, et s’il y en a une en attente.
  final DateTime? demandeLe;
  final bool demandePrevue;

  /// Une demande par jour au plus : le serveur refuse au-delà.
  bool get peutRedemander =>
      statut == StatutContact.actif &&
      etatConsentement == EtatConsentement.aConfirmer &&
      !demandePrevue &&
      (demandeLe == null ||
          DateTime.now().difference(demandeLe!) > delaiRappel);

  /// L’adresse quand le nom est inconnu.
  String get nomAffiche {
    final complet = '$prenom $nom'.trim();
    return complet.isEmpty ? email : complet;
  }

  /// Peut recevoir une campagne. Le serveur le revérifie avant chaque envoi.
  bool get joignable =>
      statut == StatutContact.actif &&
      (etatConsentement == EtatConsentement.recu ||
          etatConsentement == EtatConsentement.exception);

  EtatConsentement get etatConsentement => switch (consentement) {
    null => EtatConsentement.manquant,
    Consentement(retrait: _?) => EtatConsentement.retire,
    Consentement(:final sansConfirmation)
        when confirmeLe == null && !sansConfirmation =>
      EtatConsentement.aConfirmer,
    Consentement(base: BaseLegale.consentement) => EtatConsentement.recu,
    _ => EtatConsentement.exception,
  };
}

/// Recherche et filtres de la liste ; null ne filtre pas.
@immutable
class FiltreContacts {
  const FiltreContacts({
    this.recherche = '',
    this.statut,
    this.consentement,
    this.secteur,
    this.ville,
    this.tag,
    this.page = 0,
  });

  final String recherche;
  final StatutContact? statut;
  final EtatConsentement? consentement;
  final String? secteur;
  final String? ville;
  final String? tag;

  /// Numéro de page, à partir de 0.
  final int page;

  bool get estVide =>
      recherche.isEmpty &&
      statut == null &&
      consentement == null &&
      secteur == null &&
      ville == null &&
      tag == null;

  /// Change des critères. Les fonctions permettent de remettre un filtre à
  /// null. Sans `page`, on revient à la première.
  FiltreContacts avec({
    String? recherche,
    StatutContact? Function()? statut,
    EtatConsentement? Function()? consentement,
    String? Function()? secteur,
    String? Function()? ville,
    String? Function()? tag,
    int page = 0,
  }) => FiltreContacts(
    recherche: recherche ?? this.recherche,
    statut: statut == null ? this.statut : statut(),
    consentement: consentement == null ? this.consentement : consentement(),
    secteur: secteur == null ? this.secteur : secteur(),
    ville: ville == null ? this.ville : ville(),
    tag: tag == null ? this.tag : tag(),
    page: page,
  );
}

/// L’adresse appartient déjà à un autre contact.
class AdresseDejaUtilisee implements Exception {
  const AdresseDejaUtilisee();
}

/// Adresse de la liste de suppression, et pourquoi elle y est.
typedef AdresseBloquee = ({String email, StatutContact raison});

/// Une page de résultats, et le nombre total de contacts trouvés.
typedef PageContacts = ({List<Contact> contacts, int total});

/// Valeurs déjà utilisées, proposées dans les filtres et le formulaire.
typedef ChoixFiltres = ({
  List<String> secteurs,
  List<String> tailles,
  List<String> categories,
  List<String> villes,
  List<String> provinces,
  List<String> pays,
  List<String> tags,
});
