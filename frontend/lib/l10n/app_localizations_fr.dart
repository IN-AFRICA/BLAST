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
}
