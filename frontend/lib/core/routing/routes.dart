/// Chemins des écrans, visibles dans l’adresse sur le web.
abstract final class Routes {
  static const connexion = '/connexion';

  static const accueil = '/';
  static const contacts = '/contacts';
  static const importContacts = '$contacts/import';
  static const nouveauContact = '$contacts/nouveau';
  static const adressesBloquees = '$contacts/bloquees';
  static String contact(String id) => '$contacts/${Uri.encodeComponent(id)}';
  static String modifierContact(String id) => '${contact(id)}/modifier';
  static String historiqueContact(String id) => '${contact(id)}/historique';
  static const segments = '/segments';
  static const nouveauSegment = '$segments/nouveau';
  static String segment(String id) => '$segments/${Uri.encodeComponent(id)}';
  static const campagnes = '/campagnes';
  static const nouvelleCampagne = '$campagnes/nouvelle';
  static String campagne(String id) => '$campagnes/${Uri.encodeComponent(id)}';
  static String modifierCampagne(String id) => '${campagne(id)}/modifier';
  static const modeles = '/modeles';
  static const nouveauModele = '$modeles/nouveau';

  /// [depart] : une clé de la bibliothèque, ou une valeur de DepartModele.
  static String modeleDepuis(String depart) =>
      '$nouveauModele/${Uri.encodeComponent(depart)}';
  static String modele(String id) => '$modeles/${Uri.encodeComponent(id)}';
  static const documents = '/documents';
  static String document(String id) => '$documents/${Uri.encodeComponent(id)}';
  static const statistiques = '/statistiques';
  static const administration = '/administration';
  static const parametres = '/parametres';

  /// Vitrine du design system, en mode développement seulement.
  static const designSystem = '/design';
}
