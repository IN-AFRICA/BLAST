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

  /// No description provided for @confidentialite.
  ///
  /// In fr, this message translates to:
  /// **'Confidentialité'**
  String get confidentialite;

  /// No description provided for @designSystem.
  ///
  /// In fr, this message translates to:
  /// **'Design system'**
  String get designSystem;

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

  /// Menu à trois points de la barre du haut.
  ///
  /// In fr, this message translates to:
  /// **'Plus'**
  String get plus;

  /// No description provided for @contactsVideTitre.
  ///
  /// In fr, this message translates to:
  /// **'Aucun contact'**
  String get contactsVideTitre;

  /// No description provided for @segmentsVideTitre.
  ///
  /// In fr, this message translates to:
  /// **'Aucun segment'**
  String get segmentsVideTitre;

  /// No description provided for @campagnesVideTitre.
  ///
  /// In fr, this message translates to:
  /// **'Aucune campagne'**
  String get campagnesVideTitre;

  /// No description provided for @modelesVideTitre.
  ///
  /// In fr, this message translates to:
  /// **'Aucun modèle'**
  String get modelesVideTitre;

  /// No description provided for @statistiquesVideTitre.
  ///
  /// In fr, this message translates to:
  /// **'Aucune statistique'**
  String get statistiquesVideTitre;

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
  /// **'Mot de passe oublié ? Contactez un administrateur.'**
  String get motDePasseOublie;

  /// No description provided for @seDeconnecter.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get seDeconnecter;

  /// No description provided for @deconnexionTitre.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter ?'**
  String get deconnexionTitre;

  /// No description provided for @deconnexionEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Déconnexion en cours'**
  String get deconnexionEnCours;

  /// No description provided for @rechercherContact.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un contact'**
  String get rechercherContact;

  /// No description provided for @nombreContacts.
  ///
  /// In fr, this message translates to:
  /// **'{total, plural, =0{Aucun contact} one{{total} contact} other{{total} contacts}}'**
  String nombreContacts(int total);

  /// No description provided for @plagePagination.
  ///
  /// In fr, this message translates to:
  /// **'{debut} à {fin} sur {total}'**
  String plagePagination(int debut, int fin, int total);

  /// No description provided for @pagePrecedente.
  ///
  /// In fr, this message translates to:
  /// **'Page précédente'**
  String get pagePrecedente;

  /// No description provided for @pageSuivante.
  ///
  /// In fr, this message translates to:
  /// **'Page suivante'**
  String get pageSuivante;

  /// No description provided for @tous.
  ///
  /// In fr, this message translates to:
  /// **'Tout afficher'**
  String get tous;

  /// No description provided for @effacerFiltres.
  ///
  /// In fr, this message translates to:
  /// **'Effacer les filtres'**
  String get effacerFiltres;

  /// No description provided for @aucunResultat.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat'**
  String get aucunResultat;

  /// No description provided for @chargement.
  ///
  /// In fr, this message translates to:
  /// **'Chargement en cours'**
  String get chargement;

  /// No description provided for @chargementImpossible.
  ///
  /// In fr, this message translates to:
  /// **'Chargement impossible'**
  String get chargementImpossible;

  /// No description provided for @chargementImpossibleMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre réseau et réessayez.'**
  String get chargementImpossibleMessage;

  /// No description provided for @reessayer.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get reessayer;

  /// No description provided for @contact.
  ///
  /// In fr, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @statut.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get statut;

  /// No description provided for @statutActif.
  ///
  /// In fr, this message translates to:
  /// **'Actif'**
  String get statutActif;

  /// No description provided for @statutDesabonne.
  ///
  /// In fr, this message translates to:
  /// **'Désabonné'**
  String get statutDesabonne;

  /// No description provided for @statutRebond.
  ///
  /// In fr, this message translates to:
  /// **'Rebond'**
  String get statutRebond;

  /// No description provided for @statutPlainte.
  ///
  /// In fr, this message translates to:
  /// **'Plainte'**
  String get statutPlainte;

  /// No description provided for @consentement.
  ///
  /// In fr, this message translates to:
  /// **'Consentement'**
  String get consentement;

  /// No description provided for @consentementRecu.
  ///
  /// In fr, this message translates to:
  /// **'Reçu'**
  String get consentementRecu;

  /// No description provided for @consentementAConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'À confirmer'**
  String get consentementAConfirmer;

  /// No description provided for @consentementManquant.
  ///
  /// In fr, this message translates to:
  /// **'Manquant'**
  String get consentementManquant;

  /// No description provided for @consentementRetire.
  ///
  /// In fr, this message translates to:
  /// **'Retiré'**
  String get consentementRetire;

  /// No description provided for @consentementValeur.
  ///
  /// In fr, this message translates to:
  /// **'Consentement : {etat}'**
  String consentementValeur(String etat);

  /// No description provided for @entreprise.
  ///
  /// In fr, this message translates to:
  /// **'Entreprise'**
  String get entreprise;

  /// No description provided for @poste.
  ///
  /// In fr, this message translates to:
  /// **'Poste'**
  String get poste;

  /// No description provided for @secteur.
  ///
  /// In fr, this message translates to:
  /// **'Secteur'**
  String get secteur;

  /// No description provided for @tailleEntreprise.
  ///
  /// In fr, this message translates to:
  /// **'Effectif'**
  String get tailleEntreprise;

  /// No description provided for @categorie.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get categorie;

  /// No description provided for @ville.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get ville;

  /// No description provided for @province.
  ///
  /// In fr, this message translates to:
  /// **'Province'**
  String get province;

  /// No description provided for @pays.
  ///
  /// In fr, this message translates to:
  /// **'Pays'**
  String get pays;

  /// No description provided for @centreInteret.
  ///
  /// In fr, this message translates to:
  /// **'Centre d’intérêt'**
  String get centreInteret;

  /// No description provided for @centresInteret.
  ///
  /// In fr, this message translates to:
  /// **'Centres d’intérêt'**
  String get centresInteret;

  /// No description provided for @activite.
  ///
  /// In fr, this message translates to:
  /// **'Activité'**
  String get activite;

  /// No description provided for @localisation.
  ///
  /// In fr, this message translates to:
  /// **'Localisation'**
  String get localisation;

  /// No description provided for @etat.
  ///
  /// In fr, this message translates to:
  /// **'État'**
  String get etat;

  /// No description provided for @date.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @canal.
  ///
  /// In fr, this message translates to:
  /// **'Canal'**
  String get canal;

  /// No description provided for @texteAccepte.
  ///
  /// In fr, this message translates to:
  /// **'Texte accepté'**
  String get texteAccepte;

  /// No description provided for @dateRetrait.
  ///
  /// In fr, this message translates to:
  /// **'Date du retrait'**
  String get dateRetrait;

  /// No description provided for @nonRenseigne.
  ///
  /// In fr, this message translates to:
  /// **'Non renseigné'**
  String get nonRenseigne;

  /// No description provided for @ficheContact.
  ///
  /// In fr, this message translates to:
  /// **'Fiche du contact'**
  String get ficheContact;

  /// No description provided for @contactIntrouvable.
  ///
  /// In fr, this message translates to:
  /// **'Contact introuvable'**
  String get contactIntrouvable;

  /// No description provided for @contactIntrouvableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Il a peut-être été supprimé.'**
  String get contactIntrouvableMessage;

  /// No description provided for @blocageDesabonne.
  ///
  /// In fr, this message translates to:
  /// **'Ne recevra aucune campagne : cette personne s’est désabonnée.'**
  String get blocageDesabonne;

  /// No description provided for @blocageRebond.
  ///
  /// In fr, this message translates to:
  /// **'Ne recevra aucune campagne : les messages envoyés à cette adresse reviennent.'**
  String get blocageRebond;

  /// No description provided for @blocagePlainte.
  ///
  /// In fr, this message translates to:
  /// **'Ne recevra aucune campagne : un message a été signalé comme indésirable.'**
  String get blocagePlainte;

  /// No description provided for @blocageSansConsentement.
  ///
  /// In fr, this message translates to:
  /// **'Ne recevra aucune campagne : aucun consentement enregistré.'**
  String get blocageSansConsentement;

  /// No description provided for @blocageAConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'Ne recevra aucune campagne : son inscription n’est pas encore confirmée.'**
  String get blocageAConfirmer;

  /// No description provided for @confirmation.
  ///
  /// In fr, this message translates to:
  /// **'Confirmation'**
  String get confirmation;

  /// No description provided for @demandePrevue.
  ///
  /// In fr, this message translates to:
  /// **'La demande va partir'**
  String get demandePrevue;

  /// No description provided for @demandeEnvoyee.
  ///
  /// In fr, this message translates to:
  /// **'Demandée le {date}'**
  String demandeEnvoyee(String date);

  /// No description provided for @demanderConfirmation.
  ///
  /// In fr, this message translates to:
  /// **'Demander la confirmation'**
  String get demanderConfirmation;

  /// No description provided for @demanderDeConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'Demander une confirmation par e-mail'**
  String get demanderDeConfirmer;

  /// No description provided for @confirmationNonDemandee.
  ///
  /// In fr, this message translates to:
  /// **'Non demandée'**
  String get confirmationNonDemandee;

  /// No description provided for @accepterSansConfirmation.
  ///
  /// In fr, this message translates to:
  /// **'Accepter sans confirmation'**
  String get accepterSansConfirmation;

  /// No description provided for @accepterSansConfirmationTitre.
  ///
  /// In fr, this message translates to:
  /// **'Accepter sans confirmation ?'**
  String get accepterSansConfirmationTitre;

  /// No description provided for @accepterSansConfirmationMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette personne recevra vos campagnes sans avoir confirmé son inscription.'**
  String get accepterSansConfirmationMessage;

  /// No description provided for @accepter.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get accepter;

  /// No description provided for @blocageConsentementRetire.
  ///
  /// In fr, this message translates to:
  /// **'Ne recevra aucune campagne : le consentement a été retiré.'**
  String get blocageConsentementRetire;

  /// No description provided for @importer.
  ///
  /// In fr, this message translates to:
  /// **'Importer'**
  String get importer;

  /// No description provided for @importerContacts.
  ///
  /// In fr, this message translates to:
  /// **'Importer des contacts'**
  String get importerContacts;

  /// No description provided for @etapeSur.
  ///
  /// In fr, this message translates to:
  /// **'Étape {etape} sur {total}'**
  String etapeSur(int etape, int total);

  /// No description provided for @importFichierTitre.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un fichier'**
  String get importFichierTitre;

  /// No description provided for @importFichierAide.
  ///
  /// In fr, this message translates to:
  /// **'Une ligne par contact, avec les titres des colonnes en premier. Seule l’adresse e-mail est obligatoire.'**
  String get importFichierAide;

  /// No description provided for @importFichierLimites.
  ///
  /// In fr, this message translates to:
  /// **'CSV ou Excel (.xlsx, première feuille), {mo} Mo et {lignes} lignes au maximum.'**
  String importFichierLimites(int mo, int lignes);

  /// No description provided for @choisirFichier.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un fichier'**
  String get choisirFichier;

  /// No description provided for @fichierTropGros.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier dépasse {mo} Mo. Partagez-le en plusieurs fichiers.'**
  String fichierTropGros(int mo);

  /// No description provided for @fichierTropDeLignes.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier dépasse {lignes} lignes. Partagez-le en plusieurs fichiers.'**
  String fichierTropDeLignes(int lignes);

  /// No description provided for @fichierVide.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier ne contient aucun contact.'**
  String get fichierVide;

  /// No description provided for @fichierAncienExcel.
  ///
  /// In fr, this message translates to:
  /// **'Cet ancien format Excel (.xls) n’est pas accepté. Enregistrez le classeur en .xlsx ou en CSV.'**
  String get fichierAncienExcel;

  /// No description provided for @fichierIllisible.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier n’a pas pu être lu. Choisissez un fichier CSV ou Excel (.xlsx).'**
  String get fichierIllisible;

  /// No description provided for @importColonnesTitre.
  ///
  /// In fr, this message translates to:
  /// **'Associer les colonnes'**
  String get importColonnesTitre;

  /// No description provided for @fichierLu.
  ///
  /// In fr, this message translates to:
  /// **'{nom} : {lignes, plural, one{{lignes} ligne} other{{lignes} lignes}}'**
  String fichierLu(String nom, int lignes);

  /// No description provided for @nePasImporter.
  ///
  /// In fr, this message translates to:
  /// **'Ne pas importer'**
  String get nePasImporter;

  /// No description provided for @colonneNumero.
  ///
  /// In fr, this message translates to:
  /// **'Colonne {numero}'**
  String colonneNumero(int numero);

  /// No description provided for @exemple.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : {valeur}'**
  String exemple(String valeur);

  /// No description provided for @colonneEmailObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez la colonne des adresses.'**
  String get colonneEmailObligatoire;

  /// No description provided for @prenom.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get prenom;

  /// No description provided for @nom.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get nom;

  /// No description provided for @retour.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get retour;

  /// No description provided for @continuer.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get continuer;

  /// No description provided for @verifier.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier'**
  String get verifier;

  /// No description provided for @consentementQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Ces personnes ont-elles accepté de recevoir vos e-mails ?'**
  String get consentementQuestion;

  /// No description provided for @consentementNon.
  ///
  /// In fr, this message translates to:
  /// **'Non, ou je ne sais pas'**
  String get consentementNon;

  /// No description provided for @consentementNonDetail.
  ///
  /// In fr, this message translates to:
  /// **'Aucune campagne ne leur sera envoyée.'**
  String get consentementNonDetail;

  /// No description provided for @consentementOui.
  ///
  /// In fr, this message translates to:
  /// **'Oui, et je peux le prouver'**
  String get consentementOui;

  /// No description provided for @consentementOuiDetail.
  ///
  /// In fr, this message translates to:
  /// **'Chaque personne devra confirmer par e-mail.'**
  String get consentementOuiDetail;

  /// No description provided for @dateConsentement.
  ///
  /// In fr, this message translates to:
  /// **'Date du consentement'**
  String get dateConsentement;

  /// No description provided for @canalAide.
  ///
  /// In fr, this message translates to:
  /// **'Par exemple : formulaire du site, salon, contrat.'**
  String get canalAide;

  /// No description provided for @champObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Cette information est obligatoire.'**
  String get champObligatoire;

  /// No description provided for @importVerificationTitre.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier avant d’importer'**
  String get importVerificationTitre;

  /// No description provided for @bilan.
  ///
  /// In fr, this message translates to:
  /// **'Bilan'**
  String get bilan;

  /// No description provided for @bilanNouveaux.
  ///
  /// In fr, this message translates to:
  /// **'Nouveaux contacts à importer'**
  String get bilanNouveaux;

  /// No description provided for @rejetEmailManquant.
  ///
  /// In fr, this message translates to:
  /// **'Adresse manquante'**
  String get rejetEmailManquant;

  /// No description provided for @rejetEmailInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Adresse non valide'**
  String get rejetEmailInvalide;

  /// No description provided for @rejetDoublon.
  ///
  /// In fr, this message translates to:
  /// **'En double dans le fichier'**
  String get rejetDoublon;

  /// No description provided for @rejetDejaPresent.
  ///
  /// In fr, this message translates to:
  /// **'Déjà dans Blast, laissé tel quel'**
  String get rejetDejaPresent;

  /// No description provided for @premiersContacts.
  ///
  /// In fr, this message translates to:
  /// **'Premiers contacts'**
  String get premiersContacts;

  /// No description provided for @lignesIgnorees.
  ///
  /// In fr, this message translates to:
  /// **'Lignes ignorées'**
  String get lignesIgnorees;

  /// No description provided for @ligneRejetee.
  ///
  /// In fr, this message translates to:
  /// **'Ligne {numero}, {email} : {raison}'**
  String ligneRejetee(int numero, String email, String raison);

  /// No description provided for @ligneRejeteeVide.
  ///
  /// In fr, this message translates to:
  /// **'Ligne {numero} : {raison}'**
  String ligneRejeteeVide(int numero, String raison);

  /// No description provided for @autresLignes.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, one{et {nombre} autre ligne.} other{et {nombre} autres lignes.}}'**
  String autresLignes(int nombre);

  /// No description provided for @importerNombre.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =0{Aucun contact à importer} one{Importer {nombre} contact} other{Importer {nombre} contacts}}'**
  String importerNombre(int nombre);

  /// No description provided for @importTermine.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, one{{nombre} contact importé} other{{nombre} contacts importés}}'**
  String importTermine(int nombre);

  /// No description provided for @importSansConsentement.
  ///
  /// In fr, this message translates to:
  /// **'Sans preuve de consentement, ces contacts ne recevront aucune campagne.'**
  String get importSansConsentement;

  /// No description provided for @importerAutreFichier.
  ///
  /// In fr, this message translates to:
  /// **'Importer un autre fichier'**
  String get importerAutreFichier;

  /// No description provided for @voirContacts.
  ///
  /// In fr, this message translates to:
  /// **'Voir les contacts'**
  String get voirContacts;

  /// No description provided for @ajouter.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get ajouter;

  /// No description provided for @modifier.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get modifier;

  /// No description provided for @supprimer.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get supprimer;

  /// No description provided for @enregistrer.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get enregistrer;

  /// No description provided for @nouveauContact.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau contact'**
  String get nouveauContact;

  /// No description provided for @modifierContact.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le contact'**
  String get modifierContact;

  /// No description provided for @identite.
  ///
  /// In fr, this message translates to:
  /// **'Identité'**
  String get identite;

  /// No description provided for @autreCentreInteret.
  ///
  /// In fr, this message translates to:
  /// **'Autre centre d’intérêt'**
  String get autreCentreInteret;

  /// No description provided for @consentementQuestionContact.
  ///
  /// In fr, this message translates to:
  /// **'Cette personne a-t-elle accepté de recevoir vos e-mails ?'**
  String get consentementQuestionContact;

  /// No description provided for @contactAConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'Cette personne devra confirmer par e-mail.'**
  String get contactAConfirmer;

  /// No description provided for @contactSansConsentement.
  ///
  /// In fr, this message translates to:
  /// **'Ce contact ne recevra aucune campagne.'**
  String get contactSansConsentement;

  /// No description provided for @adresseDejaUtilisee.
  ///
  /// In fr, this message translates to:
  /// **'Un autre contact a déjà cette adresse.'**
  String get adresseDejaUtilisee;

  /// No description provided for @contactEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Contact enregistré.'**
  String get contactEnregistre;

  /// No description provided for @contactSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Contact supprimé.'**
  String get contactSupprime;

  /// No description provided for @operationImpossible.
  ///
  /// In fr, this message translates to:
  /// **'L’opération n’a pas abouti. Vérifiez votre réseau et réessayez.'**
  String get operationImpossible;

  /// No description provided for @abandonnerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner les modifications ?'**
  String get abandonnerTitre;

  /// No description provided for @abandonnerMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les informations saisies seront perdues.'**
  String get abandonnerMessage;

  /// No description provided for @abandonner.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner'**
  String get abandonner;

  /// No description provided for @supprimerContactTitre.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce contact ?'**
  String get supprimerContactTitre;

  /// No description provided for @supprimerContactMessage.
  ///
  /// In fr, this message translates to:
  /// **'La fiche sera définitivement supprimée. Si l’adresse est désabonnée, signalée ou en rebond, elle restera bloquée.'**
  String get supprimerContactMessage;

  /// No description provided for @creer.
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get creer;

  /// No description provided for @creerSegment.
  ///
  /// In fr, this message translates to:
  /// **'Créer un segment'**
  String get creerSegment;

  /// No description provided for @nouveauSegment.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau segment'**
  String get nouveauSegment;

  /// No description provided for @modifierSegment.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le segment'**
  String get modifierSegment;

  /// No description provided for @nomSegment.
  ///
  /// In fr, this message translates to:
  /// **'Nom du segment'**
  String get nomSegment;

  /// No description provided for @nomSegmentObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Donnez un nom à ce segment.'**
  String get nomSegmentObligatoire;

  /// No description provided for @segmentContactsQui.
  ///
  /// In fr, this message translates to:
  /// **'Contacts du segment'**
  String get segmentContactsQui;

  /// No description provided for @remplissent.
  ///
  /// In fr, this message translates to:
  /// **'Ils remplissent'**
  String get remplissent;

  /// No description provided for @liaisonToutes.
  ///
  /// In fr, this message translates to:
  /// **'ET : toutes ces conditions'**
  String get liaisonToutes;

  /// No description provided for @liaisonAuMoinsUne.
  ///
  /// In fr, this message translates to:
  /// **'OU : au moins une condition'**
  String get liaisonAuMoinsUne;

  /// No description provided for @liaisonAucune.
  ///
  /// In fr, this message translates to:
  /// **'SAUF : aucune condition'**
  String get liaisonAucune;

  /// No description provided for @liaisonEt.
  ///
  /// In fr, this message translates to:
  /// **'et'**
  String get liaisonEt;

  /// No description provided for @liaisonOu.
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get liaisonOu;

  /// No description provided for @condition.
  ///
  /// In fr, this message translates to:
  /// **'Condition'**
  String get condition;

  /// No description provided for @groupe.
  ///
  /// In fr, this message translates to:
  /// **'Groupe'**
  String get groupe;

  /// No description provided for @retirerCondition.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la condition'**
  String get retirerCondition;

  /// No description provided for @retirerGroupe.
  ///
  /// In fr, this message translates to:
  /// **'Retirer le groupe'**
  String get retirerGroupe;

  /// No description provided for @groupeVide.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez au moins une condition.'**
  String get groupeVide;

  /// No description provided for @information.
  ///
  /// In fr, this message translates to:
  /// **'Information'**
  String get information;

  /// No description provided for @estLUnDe.
  ///
  /// In fr, this message translates to:
  /// **'Est l’un de'**
  String get estLUnDe;

  /// No description provided for @contient.
  ///
  /// In fr, this message translates to:
  /// **'Contient'**
  String get contient;

  /// No description provided for @valeurObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins une valeur.'**
  String get valeurObligatoire;

  /// No description provided for @texteConditionObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Entrez un texte.'**
  String get texteConditionObligatoire;

  /// No description provided for @resumeParmi.
  ///
  /// In fr, this message translates to:
  /// **'{champ} : {valeurs}'**
  String resumeParmi(String champ, String valeurs);

  /// No description provided for @resumeContient.
  ///
  /// In fr, this message translates to:
  /// **'{champ} contient « {valeurs} »'**
  String resumeContient(String champ, String valeurs);

  /// No description provided for @resumeSauf.
  ///
  /// In fr, this message translates to:
  /// **'sauf {regles}'**
  String resumeSauf(String regles);

  /// No description provided for @resumeTousSauf.
  ///
  /// In fr, this message translates to:
  /// **'tous les contacts sauf {regles}'**
  String resumeTousSauf(String regles);

  /// No description provided for @audience.
  ///
  /// In fr, this message translates to:
  /// **'{joignables, plural, =0{Aucun contact joignable} one{{joignables} contact joignable} other{{joignables} contacts joignables}} sur {total}'**
  String audience(int joignables, int total);

  /// No description provided for @audienceIncomplete.
  ///
  /// In fr, this message translates to:
  /// **'Complétez les conditions pour voir l’audience.'**
  String get audienceIncomplete;

  /// No description provided for @audienceEnCalcul.
  ///
  /// In fr, this message translates to:
  /// **'Calcul de l’audience…'**
  String get audienceEnCalcul;

  /// No description provided for @audienceImpossible.
  ///
  /// In fr, this message translates to:
  /// **'L’audience n’a pas pu être calculée.'**
  String get audienceImpossible;

  /// No description provided for @segmentEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Segment enregistré.'**
  String get segmentEnregistre;

  /// No description provided for @segmentSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Segment supprimé.'**
  String get segmentSupprime;

  /// No description provided for @segmentIntrouvable.
  ///
  /// In fr, this message translates to:
  /// **'Segment introuvable'**
  String get segmentIntrouvable;

  /// No description provided for @segmentIntrouvableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Il a peut-être été supprimé.'**
  String get segmentIntrouvableMessage;

  /// No description provided for @supprimerSegmentTitre.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce segment ?'**
  String get supprimerSegmentTitre;

  /// No description provided for @supprimerSegmentMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les contacts du segment ne sont pas supprimés.'**
  String get supprimerSegmentMessage;

  /// No description provided for @creerModele.
  ///
  /// In fr, this message translates to:
  /// **'Créer un modèle'**
  String get creerModele;

  /// No description provided for @nouveauModele.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau modèle'**
  String get nouveauModele;

  /// No description provided for @modifierModele.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le modèle'**
  String get modifierModele;

  /// No description provided for @modifieLe.
  ///
  /// In fr, this message translates to:
  /// **'Modifié le {date}'**
  String modifieLe(String date);

  /// No description provided for @objetDuMessage.
  ///
  /// In fr, this message translates to:
  /// **'Objet : {objet}'**
  String objetDuMessage(String objet);

  /// No description provided for @nomModele.
  ///
  /// In fr, this message translates to:
  /// **'Nom du modèle'**
  String get nomModele;

  /// No description provided for @objetMessage.
  ///
  /// In fr, this message translates to:
  /// **'Objet du message'**
  String get objetMessage;

  /// No description provided for @contenu.
  ///
  /// In fr, this message translates to:
  /// **'Contenu'**
  String get contenu;

  /// No description provided for @apercu.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu'**
  String get apercu;

  /// No description provided for @contenuHtml.
  ///
  /// In fr, this message translates to:
  /// **'Contenu en HTML'**
  String get contenuHtml;

  /// No description provided for @variablesAide.
  ///
  /// In fr, this message translates to:
  /// **'Texte de remplacement si l’information manque : {exemple}'**
  String variablesAide(String exemple);

  /// No description provided for @insererVariable.
  ///
  /// In fr, this message translates to:
  /// **'Insérer une variable'**
  String get insererVariable;

  /// No description provided for @variableInconnue.
  ///
  /// In fr, this message translates to:
  /// **'La variable {nom} n’existe pas.'**
  String variableInconnue(String nom);

  /// No description provided for @accoladesOuvertes.
  ///
  /// In fr, this message translates to:
  /// **'Une variable est mal fermée : il faut deux accolades de chaque côté.'**
  String get accoladesOuvertes;

  /// No description provided for @titre.
  ///
  /// In fr, this message translates to:
  /// **'Titre'**
  String get titre;

  /// No description provided for @paragraphe.
  ///
  /// In fr, this message translates to:
  /// **'Paragraphe'**
  String get paragraphe;

  /// No description provided for @gras.
  ///
  /// In fr, this message translates to:
  /// **'Gras'**
  String get gras;

  /// No description provided for @liste.
  ///
  /// In fr, this message translates to:
  /// **'Liste'**
  String get liste;

  /// No description provided for @lien.
  ///
  /// In fr, this message translates to:
  /// **'Lien'**
  String get lien;

  /// No description provided for @bouton.
  ///
  /// In fr, this message translates to:
  /// **'Bouton'**
  String get bouton;

  /// No description provided for @image.
  ///
  /// In fr, this message translates to:
  /// **'Image'**
  String get image;

  /// No description provided for @descriptionImage.
  ///
  /// In fr, this message translates to:
  /// **'Description de l’image'**
  String get descriptionImage;

  /// No description provided for @votreTexte.
  ///
  /// In fr, this message translates to:
  /// **'Votre texte'**
  String get votreTexte;

  /// No description provided for @contactComplet.
  ///
  /// In fr, this message translates to:
  /// **'Contact complet'**
  String get contactComplet;

  /// No description provided for @contactIncomplet.
  ///
  /// In fr, this message translates to:
  /// **'Informations manquantes'**
  String get contactIncomplet;

  /// No description provided for @versionTexte.
  ///
  /// In fr, this message translates to:
  /// **'Version texte'**
  String get versionTexte;

  /// No description provided for @sansObjet.
  ///
  /// In fr, this message translates to:
  /// **'Sans objet'**
  String get sansObjet;

  /// No description provided for @apercuPour.
  ///
  /// In fr, this message translates to:
  /// **'À {email}'**
  String apercuPour(String email);

  /// No description provided for @piedMessage.
  ///
  /// In fr, this message translates to:
  /// **'IN AFRICA. Se désabonner'**
  String get piedMessage;

  /// No description provided for @champsACorriger.
  ///
  /// In fr, this message translates to:
  /// **'Corrigez les champs signalés.'**
  String get champsACorriger;

  /// No description provided for @modeleEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Modèle enregistré.'**
  String get modeleEnregistre;

  /// No description provided for @modeleSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Modèle supprimé.'**
  String get modeleSupprime;

  /// No description provided for @modeleIntrouvable.
  ///
  /// In fr, this message translates to:
  /// **'Modèle introuvable'**
  String get modeleIntrouvable;

  /// No description provided for @modeleIntrouvableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Il a peut-être été supprimé.'**
  String get modeleIntrouvableMessage;

  /// No description provided for @supprimerModeleTitre.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce modèle ?'**
  String get supprimerModeleTitre;

  /// No description provided for @supprimerModeleMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les campagnes déjà envoyées ne changent pas.'**
  String get supprimerModeleMessage;

  /// No description provided for @roleAdministrateur.
  ///
  /// In fr, this message translates to:
  /// **'Administrateur'**
  String get roleAdministrateur;

  /// No description provided for @roleGestionnaire.
  ///
  /// In fr, this message translates to:
  /// **'Gestionnaire'**
  String get roleGestionnaire;

  /// No description provided for @roleAnalyste.
  ///
  /// In fr, this message translates to:
  /// **'Analyste'**
  String get roleAnalyste;

  /// No description provided for @codeTitre.
  ///
  /// In fr, this message translates to:
  /// **'Code de vérification'**
  String get codeTitre;

  /// No description provided for @codeAide.
  ///
  /// In fr, this message translates to:
  /// **'Entrez le code à 6 chiffres de votre application d’authentification.'**
  String get codeAide;

  /// No description provided for @code.
  ///
  /// In fr, this message translates to:
  /// **'Code'**
  String get code;

  /// No description provided for @codeSixChiffres.
  ///
  /// In fr, this message translates to:
  /// **'Entrez les 6 chiffres du code.'**
  String get codeSixChiffres;

  /// No description provided for @codeRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Ce code n’est pas valide.'**
  String get codeRefuse;

  /// No description provided for @tropDEssais.
  ///
  /// In fr, this message translates to:
  /// **'Trop d’essais. Attendez quelques minutes avant de réessayer.'**
  String get tropDEssais;

  /// No description provided for @doubleAuth.
  ///
  /// In fr, this message translates to:
  /// **'Double authentification'**
  String get doubleAuth;

  /// No description provided for @doubleAuthCle.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez cette clé dans votre application d’authentification, puis entrez le code affiché.'**
  String get doubleAuthCle;

  /// No description provided for @activer.
  ///
  /// In fr, this message translates to:
  /// **'Activer'**
  String get activer;

  /// No description provided for @desactiver.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver'**
  String get desactiver;

  /// No description provided for @copier.
  ///
  /// In fr, this message translates to:
  /// **'Copier'**
  String get copier;

  /// No description provided for @copie.
  ///
  /// In fr, this message translates to:
  /// **'Copié.'**
  String get copie;

  /// No description provided for @desactiverDoubleAuthTitre.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver la double authentification ?'**
  String get desactiverDoubleAuthTitre;

  /// No description provided for @desactiverDoubleAuthMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre mot de passe suffira pour vous connecter.'**
  String get desactiverDoubleAuthMessage;

  /// No description provided for @consentementException.
  ///
  /// In fr, this message translates to:
  /// **'Exception'**
  String get consentementException;

  /// No description provided for @exceptionClient.
  ///
  /// In fr, this message translates to:
  /// **'Exception : client existant'**
  String get exceptionClient;

  /// No description provided for @exceptionImpersonnelle.
  ///
  /// In fr, this message translates to:
  /// **'Exception : adresse générale (contact@…)'**
  String get exceptionImpersonnelle;

  /// No description provided for @justification.
  ///
  /// In fr, this message translates to:
  /// **'Justification'**
  String get justification;

  /// No description provided for @justificationAide.
  ///
  /// In fr, this message translates to:
  /// **'Par exemple : le numéro de la facture ou l’origine de l’adresse.'**
  String get justificationAide;

  /// No description provided for @motif.
  ///
  /// In fr, this message translates to:
  /// **'Motif'**
  String get motif;

  /// No description provided for @enregistrerDesabonnement.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer un désabonnement'**
  String get enregistrerDesabonnement;

  /// No description provided for @desabonner.
  ///
  /// In fr, this message translates to:
  /// **'Désabonner'**
  String get desabonner;

  /// No description provided for @desabonnerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Désabonner ce contact ?'**
  String get desabonnerTitre;

  /// No description provided for @desabonnerMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette personne ne recevra plus aucune campagne. Vous ne pourrez pas annuler.'**
  String get desabonnerMessage;

  /// No description provided for @desabonnementEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Désabonnement enregistré.'**
  String get desabonnementEnregistre;

  /// No description provided for @adressesBloquees.
  ///
  /// In fr, this message translates to:
  /// **'Adresses bloquées'**
  String get adressesBloquees;

  /// No description provided for @aucuneAdresseBloquee.
  ///
  /// In fr, this message translates to:
  /// **'Aucune adresse bloquée'**
  String get aucuneAdresseBloquee;

  /// No description provided for @bloquer.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer'**
  String get bloquer;

  /// No description provided for @bloquerAdresseTitre.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer une adresse'**
  String get bloquerAdresseTitre;

  /// No description provided for @bloquerAdresseMessage.
  ///
  /// In fr, this message translates to:
  /// **'Elle ne recevra plus aucune campagne. Vous ne pourrez pas annuler.'**
  String get bloquerAdresseMessage;

  /// No description provided for @adresseBloquee.
  ///
  /// In fr, this message translates to:
  /// **'{email} est bloquée.'**
  String adresseBloquee(String email);

  /// No description provided for @exporterTout.
  ///
  /// In fr, this message translates to:
  /// **'Exporter tous les contacts'**
  String get exporterTout;

  /// No description provided for @exporterResultats.
  ///
  /// In fr, this message translates to:
  /// **'Exporter ces résultats'**
  String get exporterResultats;

  /// No description provided for @contactsExportes.
  ///
  /// In fr, this message translates to:
  /// **'Contacts exportés.'**
  String get contactsExportes;

  /// No description provided for @dateEtHeure.
  ///
  /// In fr, this message translates to:
  /// **'{date} à {heure}'**
  String dateEtHeure(String date, String heure);

  /// No description provided for @campagne.
  ///
  /// In fr, this message translates to:
  /// **'Campagne'**
  String get campagne;

  /// No description provided for @creerCampagne.
  ///
  /// In fr, this message translates to:
  /// **'Créer une campagne'**
  String get creerCampagne;

  /// No description provided for @nouvelleCampagne.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle campagne'**
  String get nouvelleCampagne;

  /// No description provided for @modifierCampagne.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la campagne'**
  String get modifierCampagne;

  /// No description provided for @nomCampagne.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la campagne'**
  String get nomCampagne;

  /// No description provided for @modele.
  ///
  /// In fr, this message translates to:
  /// **'Modèle'**
  String get modele;

  /// No description provided for @destinataires.
  ///
  /// In fr, this message translates to:
  /// **'Destinataires'**
  String get destinataires;

  /// No description provided for @tousLesContacts.
  ///
  /// In fr, this message translates to:
  /// **'Tous les contacts'**
  String get tousLesContacts;

  /// No description provided for @segmentSupprimeChoisi.
  ///
  /// In fr, this message translates to:
  /// **'Segment supprimé'**
  String get segmentSupprimeChoisi;

  /// No description provided for @modeleSupprimeChoisi.
  ///
  /// In fr, this message translates to:
  /// **'Modèle supprimé'**
  String get modeleSupprimeChoisi;

  /// No description provided for @rythmeEnvoi.
  ///
  /// In fr, this message translates to:
  /// **'Rythme d’envoi'**
  String get rythmeEnvoi;

  /// No description provided for @parLot.
  ///
  /// In fr, this message translates to:
  /// **'Messages par lot'**
  String get parLot;

  /// No description provided for @pauseMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Pause (minutes)'**
  String get pauseMinutes;

  /// No description provided for @rythme.
  ///
  /// In fr, this message translates to:
  /// **'{messages} messages, puis {minutes} min de pause'**
  String rythme(String messages, String minutes);

  /// No description provided for @limiteEnvoi.
  ///
  /// In fr, this message translates to:
  /// **'Limite d’envoi'**
  String get limiteEnvoi;

  /// No description provided for @messagesParHeure.
  ///
  /// In fr, this message translates to:
  /// **'{messages} messages par heure'**
  String messagesParHeure(String messages);

  /// No description provided for @nombreEntre.
  ///
  /// In fr, this message translates to:
  /// **'Entrez un nombre entre {min} et {max}.'**
  String nombreEntre(String min, String max);

  /// No description provided for @campagneEnregistree.
  ///
  /// In fr, this message translates to:
  /// **'Campagne enregistrée.'**
  String get campagneEnregistree;

  /// No description provided for @campagneSansModele.
  ///
  /// In fr, this message translates to:
  /// **'Une campagne envoie un modèle : créez en un d’abord.'**
  String get campagneSansModele;

  /// No description provided for @campagneNonModifiable.
  ///
  /// In fr, this message translates to:
  /// **'Cette campagne ne se modifie plus'**
  String get campagneNonModifiable;

  /// No description provided for @campagneNonModifiableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Seul un brouillon peut être modifié.'**
  String get campagneNonModifiableMessage;

  /// No description provided for @campagneIntrouvable.
  ///
  /// In fr, this message translates to:
  /// **'Campagne introuvable'**
  String get campagneIntrouvable;

  /// No description provided for @campagneIntrouvableMessage.
  ///
  /// In fr, this message translates to:
  /// **'Elle a peut-être été supprimée.'**
  String get campagneIntrouvableMessage;

  /// No description provided for @supprimerCampagneTitre.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette campagne ?'**
  String get supprimerCampagneTitre;

  /// No description provided for @supprimerCampagneMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le brouillon sera supprimé. Le modèle et le segment sont conservés.'**
  String get supprimerCampagneMessage;

  /// No description provided for @campagneSupprimee.
  ///
  /// In fr, this message translates to:
  /// **'Campagne supprimée.'**
  String get campagneSupprimee;

  /// No description provided for @etatBrouillon.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon'**
  String get etatBrouillon;

  /// No description provided for @etatProgrammee.
  ///
  /// In fr, this message translates to:
  /// **'Programmée'**
  String get etatProgrammee;

  /// No description provided for @etatEnCours.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get etatEnCours;

  /// No description provided for @etatEnPause.
  ///
  /// In fr, this message translates to:
  /// **'En pause'**
  String get etatEnPause;

  /// No description provided for @etatTerminee.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get etatTerminee;

  /// No description provided for @etatAnnulee.
  ///
  /// In fr, this message translates to:
  /// **'Arrêtée'**
  String get etatAnnulee;

  /// No description provided for @envoiEnAttente.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get envoiEnAttente;

  /// No description provided for @envoiEnvoye.
  ///
  /// In fr, this message translates to:
  /// **'Envoyé'**
  String get envoiEnvoye;

  /// No description provided for @envoiRebond.
  ///
  /// In fr, this message translates to:
  /// **'Rebond'**
  String get envoiRebond;

  /// No description provided for @envoiIgnore.
  ///
  /// In fr, this message translates to:
  /// **'Non envoyé'**
  String get envoiIgnore;

  /// No description provided for @envoiAnnule.
  ///
  /// In fr, this message translates to:
  /// **'Annulé'**
  String get envoiAnnule;

  /// No description provided for @departLe.
  ///
  /// In fr, this message translates to:
  /// **'Départ le {date}'**
  String departLe(String date);

  /// No description provided for @traitesSur.
  ///
  /// In fr, this message translates to:
  /// **'{traites} sur {total} destinataires traités'**
  String traitesSur(int traites, int total);

  /// No description provided for @envoyesLe.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =0{Aucun envoi} one{{nombre} envoyé} other{{nombre} envoyés}}, lancée le {date}'**
  String envoyesLe(int nombre, String date);

  /// No description provided for @resume.
  ///
  /// In fr, this message translates to:
  /// **'Résumé'**
  String get resume;

  /// No description provided for @dernierTest.
  ///
  /// In fr, this message translates to:
  /// **'Dernier test'**
  String get dernierTest;

  /// No description provided for @lanceeLe.
  ///
  /// In fr, this message translates to:
  /// **'Lancée le'**
  String get lanceeLe;

  /// No description provided for @termineeLe.
  ///
  /// In fr, this message translates to:
  /// **'Terminée le'**
  String get termineeLe;

  /// No description provided for @annuleeLe.
  ///
  /// In fr, this message translates to:
  /// **'Arrêtée le'**
  String get annuleeLe;

  /// No description provided for @envoyer.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get envoyer;

  /// No description provided for @envoyerTest.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer un test'**
  String get envoyerTest;

  /// No description provided for @testAdresses.
  ///
  /// In fr, this message translates to:
  /// **'Adresses, séparées par des virgules'**
  String get testAdresses;

  /// No description provided for @testMaximum.
  ///
  /// In fr, this message translates to:
  /// **'Cinq adresses au plus.'**
  String get testMaximum;

  /// No description provided for @testEnvoye.
  ///
  /// In fr, this message translates to:
  /// **'Test envoyé à {adresses}.'**
  String testEnvoye(String adresses);

  /// No description provided for @lancer.
  ///
  /// In fr, this message translates to:
  /// **'Lancer'**
  String get lancer;

  /// No description provided for @programmer.
  ///
  /// In fr, this message translates to:
  /// **'Programmer'**
  String get programmer;

  /// No description provided for @lancerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Lancer la campagne ?'**
  String get lancerTitre;

  /// No description provided for @lancerMessage.
  ///
  /// In fr, this message translates to:
  /// **'{joignables, plural, one{{joignables} contact recevra ce message.} other{{joignables} contacts recevront ce message.}} Un message parti ne peut pas être rattrapé.'**
  String lancerMessage(int joignables);

  /// No description provided for @sansTest.
  ///
  /// In fr, this message translates to:
  /// **'Aucun test n’a été envoyé avec le contenu actuel.'**
  String get sansTest;

  /// No description provided for @lancerMaintenant.
  ///
  /// In fr, this message translates to:
  /// **'Maintenant'**
  String get lancerMaintenant;

  /// No description provided for @lancerPlusTard.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get lancerPlusTard;

  /// No description provided for @choisirDate.
  ///
  /// In fr, this message translates to:
  /// **'Choisir la date et l’heure'**
  String get choisirDate;

  /// No description provided for @dateFuture.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une date à venir.'**
  String get dateFuture;

  /// No description provided for @campagneLancee.
  ///
  /// In fr, this message translates to:
  /// **'Campagne lancée.'**
  String get campagneLancee;

  /// No description provided for @campagneProgrammee.
  ///
  /// In fr, this message translates to:
  /// **'Campagne programmée.'**
  String get campagneProgrammee;

  /// No description provided for @lancementSansModele.
  ///
  /// In fr, this message translates to:
  /// **'Le modèle a été supprimé. Modifiez la campagne pour en choisir un autre.'**
  String get lancementSansModele;

  /// No description provided for @lancementSansSegment.
  ///
  /// In fr, this message translates to:
  /// **'Le segment a été supprimé. Modifiez la campagne pour en choisir un autre.'**
  String get lancementSansSegment;

  /// No description provided for @lancementSansContact.
  ///
  /// In fr, this message translates to:
  /// **'Aucun contact de ce segment ne peut recevoir le message.'**
  String get lancementSansContact;

  /// No description provided for @suspendre.
  ///
  /// In fr, this message translates to:
  /// **'Mettre en pause'**
  String get suspendre;

  /// No description provided for @reprendre.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre'**
  String get reprendre;

  /// No description provided for @arreterEnvoi.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter l’envoi'**
  String get arreterEnvoi;

  /// No description provided for @annulerEnvoiTitre.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter l’envoi ?'**
  String get annulerEnvoiTitre;

  /// No description provided for @annulerEnvoiMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les messages en attente ne partiront pas, et vous ne pourrez pas reprendre. Pour une interruption, mettez plutôt en pause.'**
  String get annulerEnvoiMessage;

  /// No description provided for @envoiArrete.
  ///
  /// In fr, this message translates to:
  /// **'Envoi arrêté.'**
  String get envoiArrete;

  /// No description provided for @envoiSuspendu.
  ///
  /// In fr, this message translates to:
  /// **'Envoi en pause.'**
  String get envoiSuspendu;

  /// No description provided for @envoiRepris.
  ///
  /// In fr, this message translates to:
  /// **'Envoi repris.'**
  String get envoiRepris;

  /// No description provided for @annulerProgrammation.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la programmation'**
  String get annulerProgrammation;

  /// No description provided for @programmationAnnulee.
  ///
  /// In fr, this message translates to:
  /// **'La campagne est de nouveau un brouillon.'**
  String get programmationAnnulee;

  /// No description provided for @aucunDestinataire.
  ///
  /// In fr, this message translates to:
  /// **'Aucun destinataire dans cet état.'**
  String get aucunDestinataire;

  /// No description provided for @aClique.
  ///
  /// In fr, this message translates to:
  /// **'A cliqué'**
  String get aClique;

  /// No description provided for @statEnvoyes.
  ///
  /// In fr, this message translates to:
  /// **'Envoyés'**
  String get statEnvoyes;

  /// No description provided for @statClics.
  ///
  /// In fr, this message translates to:
  /// **'Clics'**
  String get statClics;

  /// No description provided for @statDesabonnements.
  ///
  /// In fr, this message translates to:
  /// **'Désabonnements'**
  String get statDesabonnements;

  /// No description provided for @statRebonds.
  ///
  /// In fr, this message translates to:
  /// **'Rebonds'**
  String get statRebonds;

  /// No description provided for @statPlaintes.
  ///
  /// In fr, this message translates to:
  /// **'Plaintes'**
  String get statPlaintes;

  /// No description provided for @statOuvertures.
  ///
  /// In fr, this message translates to:
  /// **'Ouvertures'**
  String get statOuvertures;

  /// No description provided for @dontRemis.
  ///
  /// In fr, this message translates to:
  /// **'dont {nombre} remis'**
  String dontRemis(int nombre);

  /// No description provided for @partDesRemis.
  ///
  /// In fr, this message translates to:
  /// **'{taux} des remis'**
  String partDesRemis(String taux);

  /// No description provided for @partDesEnvoyes.
  ///
  /// In fr, this message translates to:
  /// **'{taux} des envoyés'**
  String partDesEnvoyes(String taux);

  /// No description provided for @indicatif.
  ///
  /// In fr, this message translates to:
  /// **'Indicatif'**
  String get indicatif;

  /// No description provided for @toutVoir.
  ///
  /// In fr, this message translates to:
  /// **'Tout voir'**
  String get toutVoir;

  /// No description provided for @campagnesRecentes.
  ///
  /// In fr, this message translates to:
  /// **'Campagnes récentes'**
  String get campagnesRecentes;

  /// No description provided for @derniersTrenteJours.
  ///
  /// In fr, this message translates to:
  /// **'30 derniers jours'**
  String get derniersTrenteJours;

  /// No description provided for @periodeMois.
  ///
  /// In fr, this message translates to:
  /// **'30 jours'**
  String get periodeMois;

  /// No description provided for @periodeTrimestre.
  ///
  /// In fr, this message translates to:
  /// **'90 jours'**
  String get periodeTrimestre;

  /// No description provided for @periodeAnnee.
  ///
  /// In fr, this message translates to:
  /// **'12 mois'**
  String get periodeAnnee;

  /// No description provided for @tauxClicTitre.
  ///
  /// In fr, this message translates to:
  /// **'Taux de clic par campagne'**
  String get tauxClicTitre;

  /// No description provided for @detailCampagnes.
  ///
  /// In fr, this message translates to:
  /// **'Détail par campagne'**
  String get detailCampagnes;

  /// No description provided for @plaintesASurveiller.
  ///
  /// In fr, this message translates to:
  /// **'Plaintes à surveiller'**
  String get plaintesASurveiller;

  /// No description provided for @plaintesGraves.
  ///
  /// In fr, this message translates to:
  /// **'Trop de plaintes'**
  String get plaintesGraves;

  /// No description provided for @plaintesAide.
  ///
  /// In fr, this message translates to:
  /// **'{taux} des messages remis ont été signalés comme indésirables. Restez sous 0,1 %.'**
  String plaintesAide(String taux);

  /// No description provided for @utilisateurs.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateurs'**
  String get utilisateurs;

  /// No description provided for @inviter.
  ///
  /// In fr, this message translates to:
  /// **'Inviter'**
  String get inviter;

  /// No description provided for @inviterTitre.
  ///
  /// In fr, this message translates to:
  /// **'Inviter une personne'**
  String get inviterTitre;

  /// No description provided for @invitationEnvoyee.
  ///
  /// In fr, this message translates to:
  /// **'Invitation envoyée.'**
  String get invitationEnvoyee;

  /// No description provided for @nomComplet.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get nomComplet;

  /// No description provided for @votreCompte.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte'**
  String get votreCompte;

  /// No description provided for @compteActif.
  ///
  /// In fr, this message translates to:
  /// **'Compte actif'**
  String get compteActif;

  /// No description provided for @compteDesactive.
  ///
  /// In fr, this message translates to:
  /// **'Désactivé'**
  String get compteDesactive;

  /// No description provided for @compteModifie.
  ///
  /// In fr, this message translates to:
  /// **'Compte modifié.'**
  String get compteModifie;

  /// No description provided for @compteExistant.
  ///
  /// In fr, this message translates to:
  /// **'Un compte utilise déjà cette adresse.'**
  String get compteExistant;

  /// No description provided for @dernierAdministrateur.
  ///
  /// In fr, this message translates to:
  /// **'Il doit rester au moins un administrateur actif.'**
  String get dernierAdministrateur;

  /// No description provided for @roleAdministrateurDetail.
  ///
  /// In fr, this message translates to:
  /// **'Tous les droits'**
  String get roleAdministrateurDetail;

  /// No description provided for @roleGestionnaireDetail.
  ///
  /// In fr, this message translates to:
  /// **'Contacts et campagnes'**
  String get roleGestionnaireDetail;

  /// No description provided for @roleAnalysteDetail.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques seulement'**
  String get roleAnalysteDetail;

  /// No description provided for @domaines.
  ///
  /// In fr, this message translates to:
  /// **'Domaines d’envoi'**
  String get domaines;

  /// No description provided for @domaine.
  ///
  /// In fr, this message translates to:
  /// **'Domaine'**
  String get domaine;

  /// No description provided for @domaineAide.
  ///
  /// In fr, this message translates to:
  /// **'Par exemple : news.votredomaine.com'**
  String get domaineAide;

  /// No description provided for @domaineInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Entrez un domaine, par exemple news.votredomaine.com.'**
  String get domaineInvalide;

  /// No description provided for @domaineExistant.
  ///
  /// In fr, this message translates to:
  /// **'Ce domaine est déjà dans la liste.'**
  String get domaineExistant;

  /// No description provided for @ajouterDomaine.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un domaine'**
  String get ajouterDomaine;

  /// No description provided for @aucunDomaine.
  ///
  /// In fr, this message translates to:
  /// **'Aucun domaine. Ajoutez-en un pour envoyer des campagnes.'**
  String get aucunDomaine;

  /// No description provided for @aConfigurer.
  ///
  /// In fr, this message translates to:
  /// **'À configurer'**
  String get aConfigurer;

  /// No description provided for @verifie.
  ///
  /// In fr, this message translates to:
  /// **'Vérifié'**
  String get verifie;

  /// No description provided for @dnsAide.
  ///
  /// In fr, this message translates to:
  /// **'À créer chez l’hébergeur du domaine. La prise en compte peut demander quelques heures.'**
  String get dnsAide;

  /// No description provided for @supprimerDomaineTitre.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce domaine ?'**
  String get supprimerDomaineTitre;

  /// No description provided for @supprimerDomaineMessage.
  ///
  /// In fr, this message translates to:
  /// **'Blast n’enverra plus de messages depuis ce domaine.'**
  String get supprimerDomaineMessage;

  /// No description provided for @domaineSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Domaine supprimé.'**
  String get domaineSupprime;

  /// No description provided for @journal.
  ///
  /// In fr, this message translates to:
  /// **'Journal d’audit'**
  String get journal;

  /// No description provided for @journalVide.
  ///
  /// In fr, this message translates to:
  /// **'Aucune action de ce type.'**
  String get journalVide;

  /// No description provided for @actualiser.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get actualiser;

  /// No description provided for @action.
  ///
  /// In fr, this message translates to:
  /// **'Action'**
  String get action;

  /// No description provided for @auteurEtDate.
  ///
  /// In fr, this message translates to:
  /// **'{auteur}, le {date}'**
  String auteurEtDate(String auteur, String date);

  /// No description provided for @auditConnexion.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get auditConnexion;

  /// No description provided for @auditContactEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Contact enregistré'**
  String get auditContactEnregistre;

  /// No description provided for @auditContactSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Contact supprimé'**
  String get auditContactSupprime;

  /// No description provided for @auditContactDesabonne.
  ///
  /// In fr, this message translates to:
  /// **'Contact désabonné'**
  String get auditContactDesabonne;

  /// No description provided for @auditConfirmationDemandee.
  ///
  /// In fr, this message translates to:
  /// **'Confirmation demandée'**
  String get auditConfirmationDemandee;

  /// No description provided for @auditAdresseBloquee.
  ///
  /// In fr, this message translates to:
  /// **'Adresse bloquée'**
  String get auditAdresseBloquee;

  /// No description provided for @auditContactsImportes.
  ///
  /// In fr, this message translates to:
  /// **'Contacts importés'**
  String get auditContactsImportes;

  /// No description provided for @auditContactsExportes.
  ///
  /// In fr, this message translates to:
  /// **'Contacts exportés'**
  String get auditContactsExportes;

  /// No description provided for @auditSegmentEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Segment enregistré'**
  String get auditSegmentEnregistre;

  /// No description provided for @auditSegmentSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Segment supprimé'**
  String get auditSegmentSupprime;

  /// No description provided for @auditModeleEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Modèle enregistré'**
  String get auditModeleEnregistre;

  /// No description provided for @auditModeleSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Modèle supprimé'**
  String get auditModeleSupprime;

  /// No description provided for @auditCampagneEnregistree.
  ///
  /// In fr, this message translates to:
  /// **'Campagne enregistrée'**
  String get auditCampagneEnregistree;

  /// No description provided for @auditCampagneSupprimee.
  ///
  /// In fr, this message translates to:
  /// **'Campagne supprimée'**
  String get auditCampagneSupprimee;

  /// No description provided for @auditCampagneTestee.
  ///
  /// In fr, this message translates to:
  /// **'Test envoyé'**
  String get auditCampagneTestee;

  /// No description provided for @auditCampagneLancee.
  ///
  /// In fr, this message translates to:
  /// **'Campagne lancée'**
  String get auditCampagneLancee;

  /// No description provided for @auditCampagneProgrammee.
  ///
  /// In fr, this message translates to:
  /// **'Campagne programmée'**
  String get auditCampagneProgrammee;

  /// No description provided for @auditCampagneSuspendue.
  ///
  /// In fr, this message translates to:
  /// **'Campagne mise en pause'**
  String get auditCampagneSuspendue;

  /// No description provided for @auditCampagneReprise.
  ///
  /// In fr, this message translates to:
  /// **'Campagne reprise'**
  String get auditCampagneReprise;

  /// No description provided for @auditCampagneAnnulee.
  ///
  /// In fr, this message translates to:
  /// **'Campagne arrêtée'**
  String get auditCampagneAnnulee;

  /// No description provided for @auditUtilisateurInvite.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur invité'**
  String get auditUtilisateurInvite;

  /// No description provided for @auditUtilisateurModifie.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur modifié'**
  String get auditUtilisateurModifie;

  /// No description provided for @auditDomaineAjoute.
  ///
  /// In fr, this message translates to:
  /// **'Domaine ajouté'**
  String get auditDomaineAjoute;

  /// No description provided for @auditDomaineSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Domaine supprimé'**
  String get auditDomaineSupprime;

  /// No description provided for @demandeExpiree.
  ///
  /// In fr, this message translates to:
  /// **'Le délai est dépassé. Entrez de nouveau votre mot de passe.'**
  String get demandeExpiree;

  /// No description provided for @envoiEchec.
  ///
  /// In fr, this message translates to:
  /// **'Échec'**
  String get envoiEchec;

  /// No description provided for @domaineNonVerifie.
  ///
  /// In fr, this message translates to:
  /// **'Le domaine d’envoi n’est pas vérifié. Un administrateur doit le configurer.'**
  String get domaineNonVerifie;

  /// No description provided for @envoiImpossible.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur mail ne répond pas. Réessayez dans quelques minutes.'**
  String get envoiImpossible;

  /// No description provided for @campagneDepassee.
  ///
  /// In fr, this message translates to:
  /// **'La campagne a changé entre-temps. Vérifiez son état.'**
  String get campagneDepassee;

  /// No description provided for @envoyerLien.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer un lien pour changer le mot de passe'**
  String get envoyerLien;

  /// No description provided for @lienEnvoye.
  ///
  /// In fr, this message translates to:
  /// **'Lien envoyé'**
  String get lienEnvoye;

  /// No description provided for @comparaison.
  ///
  /// In fr, this message translates to:
  /// **'Comparaison'**
  String get comparaison;

  /// No description provided for @comparerPar.
  ///
  /// In fr, this message translates to:
  /// **'Comparer par'**
  String get comparerPar;

  /// No description provided for @mesure.
  ///
  /// In fr, this message translates to:
  /// **'Mesure'**
  String get mesure;

  /// No description provided for @segment.
  ///
  /// In fr, this message translates to:
  /// **'Segment'**
  String get segment;

  /// No description provided for @nombreSur.
  ///
  /// In fr, this message translates to:
  /// **'{nombre} sur {total}'**
  String nombreSur(int nombre, int total);

  /// No description provided for @historique.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get historique;

  /// No description provided for @aucunMessageRecu.
  ///
  /// In fr, this message translates to:
  /// **'Aucun message reçu'**
  String get aucunMessageRecu;

  /// No description provided for @statRecus.
  ///
  /// In fr, this message translates to:
  /// **'Reçus'**
  String get statRecus;

  /// No description provided for @evenementEnvoye.
  ///
  /// In fr, this message translates to:
  /// **'Message envoyé'**
  String get evenementEnvoye;

  /// No description provided for @evenementOuvert.
  ///
  /// In fr, this message translates to:
  /// **'Message ouvert'**
  String get evenementOuvert;

  /// No description provided for @evenementClique.
  ///
  /// In fr, this message translates to:
  /// **'Lien ouvert'**
  String get evenementClique;

  /// No description provided for @evenementConsulte.
  ///
  /// In fr, this message translates to:
  /// **'Document consulté'**
  String get evenementConsulte;

  /// No description provided for @evenementRebond.
  ///
  /// In fr, this message translates to:
  /// **'Message revenu'**
  String get evenementRebond;

  /// No description provided for @evenementPlainte.
  ///
  /// In fr, this message translates to:
  /// **'Signalé comme indésirable'**
  String get evenementPlainte;

  /// No description provided for @evenementDesabonne.
  ///
  /// In fr, this message translates to:
  /// **'Désabonnement'**
  String get evenementDesabonne;

  /// No description provided for @messageVide.
  ///
  /// In fr, this message translates to:
  /// **'Message vide'**
  String get messageVide;

  /// No description provided for @messageHtml.
  ///
  /// In fr, this message translates to:
  /// **'HTML'**
  String get messageHtml;

  /// No description provided for @copierModele.
  ///
  /// In fr, this message translates to:
  /// **'Copier un modèle'**
  String get copierModele;

  /// No description provided for @ajouterBloc.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un bloc'**
  String get ajouterBloc;

  /// No description provided for @ajouterApres.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter après'**
  String get ajouterApres;

  /// No description provided for @blocSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Bloc supprimé.'**
  String get blocSupprime;

  /// No description provided for @retablir.
  ///
  /// In fr, this message translates to:
  /// **'Rétablir'**
  String get retablir;

  /// No description provided for @monter.
  ///
  /// In fr, this message translates to:
  /// **'Monter'**
  String get monter;

  /// No description provided for @descendre.
  ///
  /// In fr, this message translates to:
  /// **'Descendre'**
  String get descendre;

  /// No description provided for @dupliquer.
  ///
  /// In fr, this message translates to:
  /// **'Dupliquer'**
  String get dupliquer;

  /// No description provided for @texte.
  ///
  /// In fr, this message translates to:
  /// **'Texte'**
  String get texte;

  /// No description provided for @imageEtTexte.
  ///
  /// In fr, this message translates to:
  /// **'Image et texte'**
  String get imageEtTexte;

  /// No description provided for @separateur.
  ///
  /// In fr, this message translates to:
  /// **'Trait'**
  String get separateur;

  /// No description provided for @espace.
  ///
  /// In fr, this message translates to:
  /// **'Espace'**
  String get espace;

  /// No description provided for @italique.
  ///
  /// In fr, this message translates to:
  /// **'Italique'**
  String get italique;

  /// No description provided for @adresseLien.
  ///
  /// In fr, this message translates to:
  /// **'Adresse du lien'**
  String get adresseLien;

  /// No description provided for @lienInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Entrez une adresse complète, par exemple https://inafrica.tech.'**
  String get lienInvalide;

  /// No description provided for @texteBouton.
  ///
  /// In fr, this message translates to:
  /// **'Texte du bouton'**
  String get texteBouton;

  /// No description provided for @texteBoutonManquant.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez le texte du bouton.'**
  String get texteBoutonManquant;

  /// No description provided for @variableIncorrecte.
  ///
  /// In fr, this message translates to:
  /// **'Une variable est mal écrite.'**
  String get variableIncorrecte;

  /// No description provided for @documentAChoisir.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un document.'**
  String get documentAChoisir;

  /// No description provided for @ouvrirDocument.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le document'**
  String get ouvrirDocument;

  /// No description provided for @aGauche.
  ///
  /// In fr, this message translates to:
  /// **'À gauche'**
  String get aGauche;

  /// No description provided for @auCentre.
  ///
  /// In fr, this message translates to:
  /// **'Au centre'**
  String get auCentre;

  /// No description provided for @aDroite.
  ///
  /// In fr, this message translates to:
  /// **'À droite'**
  String get aDroite;

  /// No description provided for @imageAGauche.
  ///
  /// In fr, this message translates to:
  /// **'Image à gauche'**
  String get imageAGauche;

  /// No description provided for @imageADroite.
  ///
  /// In fr, this message translates to:
  /// **'Image à droite'**
  String get imageADroite;

  /// No description provided for @petit.
  ///
  /// In fr, this message translates to:
  /// **'Petit'**
  String get petit;

  /// No description provided for @moyen.
  ///
  /// In fr, this message translates to:
  /// **'Moyen'**
  String get moyen;

  /// No description provided for @grand.
  ///
  /// In fr, this message translates to:
  /// **'Grand'**
  String get grand;

  /// No description provided for @choisirImage.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une image'**
  String get choisirImage;

  /// No description provided for @changerImage.
  ///
  /// In fr, this message translates to:
  /// **'Changer l’image'**
  String get changerImage;

  /// No description provided for @imageRefusee.
  ///
  /// In fr, this message translates to:
  /// **'Cette image n’a pas pu être ajoutée. Choisissez un fichier PNG ou JPEG.'**
  String get imageRefusee;

  /// No description provided for @fichierTropLourd.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier dépasse 10 Mo.'**
  String get fichierTropLourd;

  /// No description provided for @passerEnHtml.
  ///
  /// In fr, this message translates to:
  /// **'Passer en HTML'**
  String get passerEnHtml;

  /// No description provided for @passerEnHtmlTitre.
  ///
  /// In fr, this message translates to:
  /// **'Passer en HTML ?'**
  String get passerEnHtmlTitre;

  /// No description provided for @passerEnHtmlMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ce message ne pourra plus être modifié par blocs.'**
  String get passerEnHtmlMessage;

  /// No description provided for @documents.
  ///
  /// In fr, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @document.
  ///
  /// In fr, this message translates to:
  /// **'Document'**
  String get document;

  /// No description provided for @documentsVideTitre.
  ///
  /// In fr, this message translates to:
  /// **'Aucun document'**
  String get documentsVideTitre;

  /// No description provided for @documentsVideMessage.
  ///
  /// In fr, this message translates to:
  /// **'Un document confidentiel ne part pas par e-mail : ses destinataires l’ouvrent avec un code.'**
  String get documentsVideMessage;

  /// No description provided for @ajouterDocument.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un document'**
  String get ajouterDocument;

  /// No description provided for @modifierDocument.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le document'**
  String get modifierDocument;

  /// No description provided for @nomDocument.
  ///
  /// In fr, this message translates to:
  /// **'Nom du document'**
  String get nomDocument;

  /// No description provided for @disponibleJusquau.
  ///
  /// In fr, this message translates to:
  /// **'Disponible jusqu’au'**
  String get disponibleJusquau;

  /// No description provided for @retirerDate.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la date'**
  String get retirerDate;

  /// No description provided for @sansLimite.
  ///
  /// In fr, this message translates to:
  /// **'Sans limite'**
  String get sansLimite;

  /// No description provided for @fichierAChoisir.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un fichier.'**
  String get fichierAChoisir;

  /// No description provided for @documentRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier n’est pas accepté. Choisissez un PDF, une image ou un document Office récent.'**
  String get documentRefuse;

  /// No description provided for @envoiFichier.
  ///
  /// In fr, this message translates to:
  /// **'Envoi du fichier'**
  String get envoiFichier;

  /// No description provided for @ajouteLe.
  ///
  /// In fr, this message translates to:
  /// **'Ajouté le {date}'**
  String ajouteLe(String date);

  /// No description provided for @lecteursSur.
  ///
  /// In fr, this message translates to:
  /// **'Ouvert par {lecteurs, plural, one{{lecteurs} personne} other{{lecteurs} personnes}} sur {total}'**
  String lecteursSur(int lecteurs, int total);

  /// No description provided for @expire.
  ///
  /// In fr, this message translates to:
  /// **'Expiré'**
  String get expire;

  /// No description provided for @documentExpire.
  ///
  /// In fr, this message translates to:
  /// **'Ce document a expiré : ses destinataires ne peuvent plus l’ouvrir.'**
  String get documentExpire;

  /// No description provided for @fichier.
  ///
  /// In fr, this message translates to:
  /// **'Fichier'**
  String get fichier;

  /// No description provided for @taille.
  ///
  /// In fr, this message translates to:
  /// **'Taille'**
  String get taille;

  /// No description provided for @ajoute.
  ///
  /// In fr, this message translates to:
  /// **'Ajouté le'**
  String get ajoute;

  /// No description provided for @kilooctets.
  ///
  /// In fr, this message translates to:
  /// **'{nombre} Ko'**
  String kilooctets(String nombre);

  /// No description provided for @megaoctets.
  ///
  /// In fr, this message translates to:
  /// **'{nombre} Mo'**
  String megaoctets(String nombre);

  /// No description provided for @copierLien.
  ///
  /// In fr, this message translates to:
  /// **'Copier le lien'**
  String get copierLien;

  /// No description provided for @consultations.
  ///
  /// In fr, this message translates to:
  /// **'Consultations'**
  String get consultations;

  /// No description provided for @supprimerDocumentTitre.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce document ?'**
  String get supprimerDocumentTitre;

  /// No description provided for @supprimerDocumentMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le fichier sera effacé et les liens déjà envoyés ne s’ouvriront plus.'**
  String get supprimerDocumentMessage;

  /// No description provided for @documentSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Document supprimé.'**
  String get documentSupprime;

  /// No description provided for @documentIntrouvable.
  ///
  /// In fr, this message translates to:
  /// **'Document introuvable'**
  String get documentIntrouvable;

  /// No description provided for @auditDocumentAjoute.
  ///
  /// In fr, this message translates to:
  /// **'Document ajouté'**
  String get auditDocumentAjoute;

  /// No description provided for @auditDocumentModifie.
  ///
  /// In fr, this message translates to:
  /// **'Document modifié'**
  String get auditDocumentModifie;

  /// No description provided for @auditDocumentSupprime.
  ///
  /// In fr, this message translates to:
  /// **'Document supprimé'**
  String get auditDocumentSupprime;

  /// No description provided for @auditDocumentConsulte.
  ///
  /// In fr, this message translates to:
  /// **'Document consulté'**
  String get auditDocumentConsulte;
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
