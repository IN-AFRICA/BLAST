// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Blast';

  @override
  String get accueilSlogan => 'IN AFRICA’s email broadcasting.';

  @override
  String get parametres => 'Settings';

  @override
  String get langue => 'Language';

  @override
  String get langueDescription =>
      'Language of the Blast interface on this device.';

  @override
  String get langueAppareil => 'Device language';

  @override
  String get langueEnregistree => 'Language saved.';

  @override
  String get annuler => 'Cancel';

  @override
  String get developpement => 'Development';

  @override
  String get designSystem => 'Design system';

  @override
  String get designSystemDescription =>
      'Colours, text and components of the IN AFRICA identity.';

  @override
  String get accueil => 'Home';

  @override
  String get contacts => 'Contacts';

  @override
  String get segments => 'Segments';

  @override
  String get campagnes => 'Campaigns';

  @override
  String get modeles => 'Templates';

  @override
  String get statistiques => 'Statistics';

  @override
  String get administration => 'Administration';

  @override
  String get plus => 'More';

  @override
  String get contactsVideTitre => 'No contacts';

  @override
  String get contactsVideMessage =>
      'Your contacts will appear here once imported from CSV or Excel, or added by hand.';

  @override
  String get segmentsVideTitre => 'No segments';

  @override
  String get segmentsVideMessage =>
      'A segment groups contacts by conditions: industry, city, interests.';

  @override
  String get campagnesVideTitre => 'No campaigns';

  @override
  String get campagnesVideMessage =>
      'Your campaigns will appear here, from draft to delivery.';

  @override
  String get modelesVideTitre => 'No templates';

  @override
  String get modelesVideMessage =>
      'A template keeps a message’s subject and content, ready to reuse in any campaign.';

  @override
  String get statistiquesVideTitre => 'No statistics';

  @override
  String get statistiquesVideMessage =>
      'Sends, clicks, bounces and unsubscribes will appear here after the first campaign.';

  @override
  String get administrationVideTitre => 'No users';

  @override
  String get administrationVideMessage =>
      'Users, their roles and the audit log will appear here.';

  @override
  String get connexionTitre => 'Sign in';

  @override
  String get email => 'Email address';

  @override
  String get emailInvalide => 'This address is not valid.';

  @override
  String get motDePasse => 'Password';

  @override
  String get motDePasseObligatoire => 'Enter your password.';

  @override
  String get afficherMotDePasse => 'Show password';

  @override
  String get masquerMotDePasse => 'Hide password';

  @override
  String get seConnecter => 'Sign in';

  @override
  String get connexionEnCours => 'Signing in';

  @override
  String get connexionRefusee => 'Incorrect address or password.';

  @override
  String get connexionImpossible =>
      'Could not sign in. Check your connection and try again.';

  @override
  String get motDePasseOublie =>
      'Forgot your password? Ask a Blast administrator to reset it.';

  @override
  String get compte => 'Account';

  @override
  String compteConnecte(String email) {
    return 'Signed in as $email';
  }

  @override
  String get seDeconnecter => 'Sign out';
}
