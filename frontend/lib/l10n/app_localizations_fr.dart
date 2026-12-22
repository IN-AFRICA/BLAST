// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Blast';

  @override
  String get accueilSlogan => 'La diffusion d’e-mails d’IN AFRICA.';

  @override
  String get parametres => 'Paramètres';

  @override
  String get langue => 'Langue';

  @override
  String get langueDescription =>
      'Langue de l’interface de Blast, sur cet appareil.';

  @override
  String get langueAppareil => 'Langue de l’appareil';

  @override
  String get langueEnregistree => 'Langue enregistrée.';

  @override
  String get annuler => 'Annuler';

  @override
  String get developpement => 'Développement';

  @override
  String get designSystem => 'Design system';

  @override
  String get designSystemDescription =>
      'Couleurs, textes et composants de l’identité IN AFRICA.';

  @override
  String get accueil => 'Accueil';

  @override
  String get contacts => 'Contacts';

  @override
  String get segments => 'Segments';

  @override
  String get campagnes => 'Campagnes';

  @override
  String get modeles => 'Modèles';

  @override
  String get statistiques => 'Statistiques';

  @override
  String get administration => 'Administration';

  @override
  String get plus => 'Plus';

  @override
  String get contactsVideTitre => 'Aucun contact';

  @override
  String get contactsVideMessage =>
      'Vos contacts s’afficheront ici, après un import CSV ou Excel ou un ajout à la main.';

  @override
  String get segmentsVideTitre => 'Aucun segment';

  @override
  String get segmentsVideMessage =>
      'Un segment regroupe des contacts selon des conditions : secteur, ville, centres d’intérêt.';

  @override
  String get campagnesVideTitre => 'Aucune campagne';

  @override
  String get campagnesVideMessage =>
      'Vos campagnes s’afficheront ici, du brouillon à l’envoi.';

  @override
  String get modelesVideTitre => 'Aucun modèle';

  @override
  String get modelesVideMessage =>
      'Un modèle garde l’objet et le contenu d’un message, à réutiliser d’une campagne à l’autre.';

  @override
  String get statistiquesVideTitre => 'Aucune statistique';

  @override
  String get statistiquesVideMessage =>
      'Les envois, clics, rebonds et désabonnements s’afficheront ici après la première campagne.';

  @override
  String get administrationVideTitre => 'Aucun utilisateur';

  @override
  String get administrationVideMessage =>
      'Les utilisateurs, leurs rôles et le journal d’audit s’afficheront ici.';

  @override
  String get connexionTitre => 'Connexion';

  @override
  String get email => 'Adresse e-mail';

  @override
  String get emailInvalide => 'Cette adresse n’est pas valide.';

  @override
  String get motDePasse => 'Mot de passe';

  @override
  String get motDePasseObligatoire => 'Entrez votre mot de passe.';

  @override
  String get afficherMotDePasse => 'Afficher le mot de passe';

  @override
  String get masquerMotDePasse => 'Masquer le mot de passe';

  @override
  String get seConnecter => 'Se connecter';

  @override
  String get connexionEnCours => 'Connexion en cours';

  @override
  String get connexionRefusee => 'Adresse ou mot de passe incorrect.';

  @override
  String get connexionImpossible =>
      'Connexion impossible. Vérifiez votre réseau et réessayez.';

  @override
  String get motDePasseOublie =>
      'Mot de passe oublié ? Demandez à un administrateur de Blast de le réinitialiser.';

  @override
  String get compte => 'Compte';

  @override
  String compteConnecte(String email) {
    return 'Connecté avec $email';
  }

  @override
  String get seDeconnecter => 'Se déconnecter';

  @override
  String get rechercherContact => 'Rechercher un contact';

  @override
  String nombreContacts(int total) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$totalString contacts',
      one: '$totalString contact',
      zero: 'Aucun contact',
    );
    return '$_temp0';
  }

  @override
  String plagePagination(int debut, int fin, int total) {
    final intl.NumberFormat debutNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String debutString = debutNumberFormat.format(debut);
    final intl.NumberFormat finNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String finString = finNumberFormat.format(fin);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$debutString à $finString sur $totalString';
  }

  @override
  String get pagePrecedente => 'Page précédente';

  @override
  String get pageSuivante => 'Page suivante';

  @override
  String get tous => 'Tout afficher';

  @override
  String get effacerFiltres => 'Effacer les filtres';

  @override
  String get aucunResultat => 'Aucun résultat';

  @override
  String get aucunResultatMessage =>
      'Aucun contact ne correspond à cette recherche et à ces filtres.';

  @override
  String get chargementImpossible => 'Chargement impossible';

  @override
  String get chargementImpossibleMessage =>
      'Vérifiez votre réseau et réessayez.';

  @override
  String get reessayer => 'Réessayer';

  @override
  String get contact => 'Contact';

  @override
  String get statut => 'Statut';

  @override
  String get statutActif => 'Actif';

  @override
  String get statutDesabonne => 'Désabonné';

  @override
  String get statutRebond => 'Rebond';

  @override
  String get statutPlainte => 'Plainte';

  @override
  String get consentement => 'Consentement';

  @override
  String get consentementRecu => 'Reçu';

  @override
  String get consentementManquant => 'Manquant';

  @override
  String get consentementRetire => 'Retiré';

  @override
  String consentementValeur(String etat) {
    return 'Consentement : $etat';
  }

  @override
  String get entreprise => 'Entreprise';

  @override
  String get poste => 'Poste';

  @override
  String get secteur => 'Secteur';

  @override
  String get tailleEntreprise => 'Effectif';

  @override
  String get categorie => 'Catégorie';

  @override
  String get ville => 'Ville';

  @override
  String get province => 'Province';

  @override
  String get pays => 'Pays';

  @override
  String get centreInteret => 'Centre d’intérêt';

  @override
  String get centresInteret => 'Centres d’intérêt';

  @override
  String get activite => 'Activité';

  @override
  String get localisation => 'Localisation';

  @override
  String get etat => 'État';

  @override
  String get date => 'Date';

  @override
  String get canal => 'Canal';

  @override
  String get texteAccepte => 'Texte accepté';

  @override
  String get dateRetrait => 'Date du retrait';

  @override
  String get nonRenseigne => 'Non renseigné';

  @override
  String get ficheContact => 'Fiche du contact';

  @override
  String get contactIntrouvable => 'Contact introuvable';

  @override
  String get contactIntrouvableMessage => 'Il a peut-être été supprimé.';

  @override
  String get blocageDesabonne =>
      'Ne recevra aucune campagne : cette personne s’est désabonnée.';

  @override
  String get blocageRebond =>
      'Ne recevra aucune campagne : les messages envoyés à cette adresse reviennent.';

  @override
  String get blocagePlainte =>
      'Ne recevra aucune campagne : un message a été signalé comme indésirable.';

  @override
  String get blocageSansConsentement =>
      'Ne recevra aucune campagne : aucun consentement enregistré.';

  @override
  String get blocageConsentementRetire =>
      'Ne recevra aucune campagne : le consentement a été retiré.';
}
