import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Blast'**
  String get appTitle;

  /// Phrase sous le nom de l’application, sur l’accueil.
  ///
  /// In fr, this message translates to:
  /// **'La diffusion d’e-mails d’IN AFRICA.'**
  String get accueilSlogan;

  /// No description provided for @parametres.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get parametres;

  /// No description provided for @langue.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get langue;

  /// No description provided for @langueDescription.
  ///
  /// In fr, this message translates to:
  /// **'Langue de l’interface de Blast, sur cet appareil.'**
  String get langueDescription;

  /// Option qui suit la langue du téléphone ou de l’ordinateur.
  ///
  /// In fr, this message translates to:
  /// **'Langue de l’appareil'**
  String get langueAppareil;

  /// No description provided for @langueEnregistree.
  ///
  /// In fr, this message translates to:
  /// **'Langue enregistrée.'**
  String get langueEnregistree;

  /// No description provided for @annuler.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get annuler;

  /// No description provided for @developpement.
  ///
  /// In fr, this message translates to:
  /// **'Développement'**
  String get developpement;

  /// No description provided for @designSystem.
  ///
  /// In fr, this message translates to:
  /// **'Design system'**
  String get designSystem;

  /// No description provided for @designSystemDescription.
  ///
  /// In fr, this message translates to:
  /// **'Couleurs, textes et composants de l’identité IN AFRICA.'**
  String get designSystemDescription;

  /// No description provided for @accueil.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get accueil;

  /// No description provided for @contacts.
  ///
  /// In fr, this message translates to:
  /// **'Contacts'**
  String get contacts;

  /// No description provided for @segments.
  ///
  /// In fr, this message translates to:
  /// **'Segments'**
  String get segments;

  /// No description provided for @campagnes.
  ///
  /// In fr, this message translates to:
  /// **'Campagnes'**
  String get campagnes;

  /// No description provided for @modeles.
  ///
  /// In fr, this message translates to:
  /// **'Modèles'**
  String get modeles;

  /// No description provided for @statistiques.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques'**
  String get statistiques;

  /// No description provided for @administration.
  ///
  /// In fr, this message translates to:
  /// **'Administration'**
  String get administration;

  /// Onglet du téléphone qui ouvre les autres sections.
  ///
  /// In fr, this message translates to:
  /// **'Plus'**
  String get plus;

  /// No description provided for @contactsVideTitre.
  ///
  /// In fr, this message translates to:
  /// **'Aucun contact'**
  String get contactsVideTitre;

  /// No description provided for @contactsVideMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vos contacts s’afficheront ici, après un import CSV ou Excel ou un ajout à la main.'**
  String get contactsVideMessage;

  /// No description provided for @segmentsVideTitre.
  ///
  /// In fr, this message translates to:
  /// **'Aucun segment'**
  String get segmentsVideTitre;

  /// No description provided for @segmentsVideMessage.
  ///
  /// In fr, this message translates to:
  /// **'Un segment regroupe des contacts selon des conditions : secteur, ville, centres d’intérêt.'**
  String get segmentsVideMessage;

  /// No description provided for @campagnesVideTitre.
  ///
  /// In fr, this message translates to:
  /// **'Aucune campagne'**
  String get campagnesVideTitre;

  /// No description provided for @campagnesVideMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vos campagnes s’afficheront ici, du brouillon à l’envoi.'**
  String get campagnesVideMessage;

  /// No description provided for @modelesVideTitre.
  ///
  /// In fr, this message translates to:
  /// **'Aucun modèle'**
  String get modelesVideTitre;

  /// No description provided for @modelesVideMessage.
  ///
  /// In fr, this message translates to:
  /// **'Un modèle garde l’objet et le contenu d’un message, à réutiliser d’une campagne à l’autre.'**
  String get modelesVideMessage;

  /// No description provided for @statistiquesVideTitre.
  ///
  /// In fr, this message translates to:
  /// **'Aucune statistique'**
  String get statistiquesVideTitre;

  /// No description provided for @statistiquesVideMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les envois, clics, rebonds et désabonnements s’afficheront ici après la première campagne.'**
  String get statistiquesVideMessage;

  /// No description provided for @administrationVideTitre.
  ///
  /// In fr, this message translates to:
  /// **'Aucun utilisateur'**
  String get administrationVideTitre;

  /// No description provided for @administrationVideMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les utilisateurs, leurs rôles et le journal d’audit s’afficheront ici.'**
  String get administrationVideMessage;

  /// No description provided for @connexionTitre.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get connexionTitre;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get email;

  /// No description provided for @emailInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Cette adresse n’est pas valide.'**
  String get emailInvalide;

  /// No description provided for @motDePasse.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get motDePasse;

  /// No description provided for @motDePasseObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre mot de passe.'**
  String get motDePasseObligatoire;

  /// No description provided for @afficherMotDePasse.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get afficherMotDePasse;

  /// No description provided for @masquerMotDePasse.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get masquerMotDePasse;

  /// No description provided for @seConnecter.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get seConnecter;

  /// No description provided for @connexionEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Connexion en cours'**
  String get connexionEnCours;

  /// No description provided for @connexionRefusee.
  ///
  /// In fr, this message translates to:
  /// **'Adresse ou mot de passe incorrect.'**
  String get connexionRefusee;

  /// No description provided for @connexionImpossible.
  ///
  /// In fr, this message translates to:
  /// **'Connexion impossible. Vérifiez votre réseau et réessayez.'**
  String get connexionImpossible;

  /// No description provided for @motDePasseOublie.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ? Demandez à un administrateur de Blast de le réinitialiser.'**
  String get motDePasseOublie;

  /// No description provided for @compte.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get compte;

  /// No description provided for @compteConnecte.
  ///
  /// In fr, this message translates to:
  /// **'Connecté avec {email}'**
  String compteConnecte(String email);

  /// No description provided for @seDeconnecter.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get seDeconnecter;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
