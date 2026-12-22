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

  /// No description provided for @aucunResultatMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucun contact ne correspond à cette recherche et à ces filtres.'**
  String get aucunResultatMessage;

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
  /// **'Un contact par ligne, avec les titres des colonnes sur la première ligne. Seule l’adresse e-mail est obligatoire. Pour un classeur Excel, la première feuille est lue.'**
  String get importFichierAide;

  /// No description provided for @importFichierLimites.
  ///
  /// In fr, this message translates to:
  /// **'CSV ou Excel (.xlsx), {mo} Mo et {lignes} lignes au maximum.'**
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

  /// No description provided for @importColonnesAide.
  ///
  /// In fr, this message translates to:
  /// **'Pour chaque information, choisissez la colonne du fichier qui la contient.'**
  String get importColonnesAide;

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
  /// **'Les contacts seront importés, mais aucune campagne ne leur sera envoyée.'**
  String get consentementNonDetail;

  /// No description provided for @consentementOui.
  ///
  /// In fr, this message translates to:
  /// **'Oui, et je peux le prouver'**
  String get consentementOui;

  /// No description provided for @consentementOuiDetail.
  ///
  /// In fr, this message translates to:
  /// **'La même preuve sera enregistrée pour tous les contacts du fichier.'**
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

  /// No description provided for @importAvecConsentement.
  ///
  /// In fr, this message translates to:
  /// **'La preuve du consentement est enregistrée sur chaque fiche.'**
  String get importAvecConsentement;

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

  /// No description provided for @contactSansConsentement.
  ///
  /// In fr, this message translates to:
  /// **'Ce contact ne recevra aucune campagne.'**
  String get contactSansConsentement;

  /// No description provided for @contactAvecConsentement.
  ///
  /// In fr, this message translates to:
  /// **'La preuve sera enregistrée sur la fiche.'**
  String get contactAvecConsentement;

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

  /// No description provided for @nomModeleAide.
  ///
  /// In fr, this message translates to:
  /// **'Pour vous repérer, jamais montré aux destinataires.'**
  String get nomModeleAide;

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
  /// **'Après une variable, une barre donne le texte à écrire si l’information manque : {exemple}'**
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

  /// No description provided for @piedMessageAide.
  ///
  /// In fr, this message translates to:
  /// **'L’émetteur et le lien de désabonnement sont ajoutés à chaque message.'**
  String get piedMessageAide;

  /// No description provided for @modeleInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Corrigez les champs signalés.'**
  String get modeleInvalide;

  /// No description provided for @modificationsNonEnregistrees.
  ///
  /// In fr, this message translates to:
  /// **'Modifications non enregistrées'**
  String get modificationsNonEnregistrees;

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
