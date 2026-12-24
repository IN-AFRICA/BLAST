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
  String get parametres => 'Paramètres';

  @override
  String get langue => 'Langue';

  @override
  String get langueAppareil => 'Langue de l’appareil';

  @override
  String get langueEnregistree => 'Langue enregistrée.';

  @override
  String get annuler => 'Annuler';

  @override
  String get developpement => 'Développement';

  @override
  String get confidentialite => 'Confidentialité';

  @override
  String get designSystem => 'Design system';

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
  String get segmentsVideTitre => 'Aucun segment';

  @override
  String get campagnesVideTitre => 'Aucune campagne';

  @override
  String get modelesVideTitre => 'Aucun modèle';

  @override
  String get statistiquesVideTitre => 'Aucune statistique';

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
      'Mot de passe oublié ? Contactez un administrateur.';

  @override
  String get seDeconnecter => 'Se déconnecter';

  @override
  String get deconnexionTitre => 'Se déconnecter ?';

  @override
  String get deconnexionEnCours => 'Déconnexion en cours';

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
  String get chargement => 'Chargement en cours';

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
  String get consentementAConfirmer => 'À confirmer';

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
  String get blocageAConfirmer =>
      'Ne recevra aucune campagne : son inscription n’est pas encore confirmée.';

  @override
  String get confirmation => 'Confirmation';

  @override
  String get demandePrevue => 'La demande va partir';

  @override
  String demandeEnvoyee(String date) {
    return 'Demandée le $date';
  }

  @override
  String get demanderConfirmation => 'Demander la confirmation';

  @override
  String get demanderDeConfirmer => 'Demander une confirmation par e-mail';

  @override
  String get confirmationNonDemandee => 'Non demandée';

  @override
  String get accepterSansConfirmation => 'Accepter sans confirmation';

  @override
  String get accepterSansConfirmationTitre => 'Accepter sans confirmation ?';

  @override
  String get accepterSansConfirmationMessage =>
      'Cette personne recevra vos campagnes sans avoir confirmé son inscription.';

  @override
  String get accepter => 'Accepter';

  @override
  String get blocageConsentementRetire =>
      'Ne recevra aucune campagne : le consentement a été retiré.';

  @override
  String get importer => 'Importer';

  @override
  String get importerContacts => 'Importer des contacts';

  @override
  String etapeSur(int etape, int total) {
    final intl.NumberFormat etapeNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String etapeString = etapeNumberFormat.format(etape);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Étape $etapeString sur $totalString';
  }

  @override
  String get importFichierTitre => 'Choisir un fichier';

  @override
  String get importFichierAide =>
      'Une ligne par contact, avec les titres des colonnes en premier. Seule l’adresse e-mail est obligatoire.';

  @override
  String importFichierLimites(int mo, int lignes) {
    final intl.NumberFormat moNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String moString = moNumberFormat.format(mo);
    final intl.NumberFormat lignesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String lignesString = lignesNumberFormat.format(lignes);

    return 'CSV ou Excel (.xlsx, première feuille), $moString Mo et $lignesString lignes au maximum.';
  }

  @override
  String get choisirFichier => 'Choisir un fichier';

  @override
  String fichierTropGros(int mo) {
    final intl.NumberFormat moNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String moString = moNumberFormat.format(mo);

    return 'Ce fichier dépasse $moString Mo. Partagez-le en plusieurs fichiers.';
  }

  @override
  String fichierTropDeLignes(int lignes) {
    final intl.NumberFormat lignesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String lignesString = lignesNumberFormat.format(lignes);

    return 'Ce fichier dépasse $lignesString lignes. Partagez-le en plusieurs fichiers.';
  }

  @override
  String get fichierVide => 'Ce fichier ne contient aucun contact.';

  @override
  String get fichierAncienExcel =>
      'Cet ancien format Excel (.xls) n’est pas accepté. Enregistrez le classeur en .xlsx ou en CSV.';

  @override
  String get fichierIllisible =>
      'Ce fichier n’a pas pu être lu. Choisissez un fichier CSV ou Excel (.xlsx).';

  @override
  String get importColonnesTitre => 'Associer les colonnes';

  @override
  String fichierLu(String nom, int lignes) {
    final intl.NumberFormat lignesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String lignesString = lignesNumberFormat.format(lignes);

    String _temp0 = intl.Intl.pluralLogic(
      lignes,
      locale: localeName,
      other: '$lignesString lignes',
      one: '$lignesString ligne',
    );
    return '$nom : $_temp0';
  }

  @override
  String get nePasImporter => 'Ne pas importer';

  @override
  String colonneNumero(int numero) {
    final intl.NumberFormat numeroNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numeroString = numeroNumberFormat.format(numero);

    return 'Colonne $numeroString';
  }

  @override
  String exemple(String valeur) {
    return 'Exemple : $valeur';
  }

  @override
  String get colonneEmailObligatoire => 'Choisissez la colonne des adresses.';

  @override
  String get prenom => 'Prénom';

  @override
  String get nom => 'Nom';

  @override
  String get retour => 'Retour';

  @override
  String get continuer => 'Continuer';

  @override
  String get verifier => 'Vérifier';

  @override
  String get consentementQuestion =>
      'Ces personnes ont-elles accepté de recevoir vos e-mails ?';

  @override
  String get consentementNon => 'Non, ou je ne sais pas';

  @override
  String get consentementNonDetail => 'Aucune campagne ne leur sera envoyée.';

  @override
  String get consentementOui => 'Oui, et je peux le prouver';

  @override
  String get consentementOuiDetail =>
      'Chaque personne devra confirmer par e-mail.';

  @override
  String get dateConsentement => 'Date du consentement';

  @override
  String get canalAide => 'Par exemple : formulaire du site, salon, contrat.';

  @override
  String get champObligatoire => 'Cette information est obligatoire.';

  @override
  String get importVerificationTitre => 'Vérifier avant d’importer';

  @override
  String get bilan => 'Bilan';

  @override
  String get bilanNouveaux => 'Nouveaux contacts à importer';

  @override
  String get rejetEmailManquant => 'Adresse manquante';

  @override
  String get rejetEmailInvalide => 'Adresse non valide';

  @override
  String get rejetDoublon => 'En double dans le fichier';

  @override
  String get rejetDejaPresent => 'Déjà dans Blast, laissé tel quel';

  @override
  String get premiersContacts => 'Premiers contacts';

  @override
  String get lignesIgnorees => 'Lignes ignorées';

  @override
  String ligneRejetee(int numero, String email, String raison) {
    final intl.NumberFormat numeroNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numeroString = numeroNumberFormat.format(numero);

    return 'Ligne $numeroString, $email : $raison';
  }

  @override
  String ligneRejeteeVide(int numero, String raison) {
    final intl.NumberFormat numeroNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numeroString = numeroNumberFormat.format(numero);

    return 'Ligne $numeroString : $raison';
  }

  @override
  String autresLignes(int nombre) {
    final intl.NumberFormat nombreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nombreString = nombreNumberFormat.format(nombre);

    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: 'et $nombreString autres lignes.',
      one: 'et $nombreString autre ligne.',
    );
    return '$_temp0';
  }

  @override
  String importerNombre(int nombre) {
    final intl.NumberFormat nombreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nombreString = nombreNumberFormat.format(nombre);

    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: 'Importer $nombreString contacts',
      one: 'Importer $nombreString contact',
      zero: 'Aucun contact à importer',
    );
    return '$_temp0';
  }

  @override
  String importTermine(int nombre) {
    final intl.NumberFormat nombreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nombreString = nombreNumberFormat.format(nombre);

    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombreString contacts importés',
      one: '$nombreString contact importé',
    );
    return '$_temp0';
  }

  @override
  String get importSansConsentement =>
      'Sans preuve de consentement, ces contacts ne recevront aucune campagne.';

  @override
  String get importerAutreFichier => 'Importer un autre fichier';

  @override
  String get voirContacts => 'Voir les contacts';

  @override
  String get ajouter => 'Ajouter';

  @override
  String get modifier => 'Modifier';

  @override
  String get supprimer => 'Supprimer';

  @override
  String get enregistrer => 'Enregistrer';

  @override
  String get nouveauContact => 'Nouveau contact';

  @override
  String get modifierContact => 'Modifier le contact';

  @override
  String get identite => 'Identité';

  @override
  String get autreCentreInteret => 'Autre centre d’intérêt';

  @override
  String get consentementQuestionContact =>
      'Cette personne a-t-elle accepté de recevoir vos e-mails ?';

  @override
  String get contactAConfirmer => 'Cette personne devra confirmer par e-mail.';

  @override
  String get contactSansConsentement =>
      'Ce contact ne recevra aucune campagne.';

  @override
  String get adresseDejaUtilisee => 'Un autre contact a déjà cette adresse.';

  @override
  String get contactEnregistre => 'Contact enregistré.';

  @override
  String get contactSupprime => 'Contact supprimé.';

  @override
  String get operationImpossible =>
      'L’opération n’a pas abouti. Vérifiez votre réseau et réessayez.';

  @override
  String get abandonnerTitre => 'Abandonner les modifications ?';

  @override
  String get abandonnerMessage => 'Les informations saisies seront perdues.';

  @override
  String get abandonner => 'Abandonner';

  @override
  String get supprimerContactTitre => 'Supprimer ce contact ?';

  @override
  String get supprimerContactMessage =>
      'La fiche sera définitivement supprimée. Si l’adresse est désabonnée, signalée ou en rebond, elle restera bloquée.';

  @override
  String get creer => 'Créer';

  @override
  String get creerSegment => 'Créer un segment';

  @override
  String get nouveauSegment => 'Nouveau segment';

  @override
  String get modifierSegment => 'Modifier le segment';

  @override
  String get nomSegment => 'Nom du segment';

  @override
  String get nomSegmentObligatoire => 'Donnez un nom à ce segment.';

  @override
  String get segmentContactsQui => 'Contacts du segment';

  @override
  String get remplissent => 'Ils remplissent';

  @override
  String get liaisonToutes => 'ET : toutes ces conditions';

  @override
  String get liaisonAuMoinsUne => 'OU : au moins une condition';

  @override
  String get liaisonAucune => 'SAUF : aucune condition';

  @override
  String get liaisonEt => 'et';

  @override
  String get liaisonOu => 'ou';

  @override
  String get condition => 'Condition';

  @override
  String get groupe => 'Groupe';

  @override
  String get retirerCondition => 'Retirer la condition';

  @override
  String get retirerGroupe => 'Retirer le groupe';

  @override
  String get groupeVide => 'Ajoutez au moins une condition.';

  @override
  String get information => 'Information';

  @override
  String get estLUnDe => 'Est l’un de';

  @override
  String get contient => 'Contient';

  @override
  String get valeurObligatoire => 'Choisissez au moins une valeur.';

  @override
  String get texteConditionObligatoire => 'Entrez un texte.';

  @override
  String resumeParmi(String champ, String valeurs) {
    return '$champ : $valeurs';
  }

  @override
  String resumeContient(String champ, String valeurs) {
    return '$champ contient « $valeurs »';
  }

  @override
  String resumeSauf(String regles) {
    return 'sauf $regles';
  }

  @override
  String resumeTousSauf(String regles) {
    return 'tous les contacts sauf $regles';
  }

  @override
  String audience(int joignables, int total) {
    final intl.NumberFormat joignablesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String joignablesString = joignablesNumberFormat.format(joignables);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    String _temp0 = intl.Intl.pluralLogic(
      joignables,
      locale: localeName,
      other: '$joignablesString contacts joignables',
      one: '$joignablesString contact joignable',
      zero: 'Aucun contact joignable',
    );
    return '$_temp0 sur $totalString';
  }

  @override
  String get audienceIncomplete =>
      'Complétez les conditions pour voir l’audience.';

  @override
  String get audienceEnCalcul => 'Calcul de l’audience…';

  @override
  String get audienceImpossible => 'L’audience n’a pas pu être calculée.';

  @override
  String get segmentEnregistre => 'Segment enregistré.';

  @override
  String get segmentSupprime => 'Segment supprimé.';

  @override
  String get segmentIntrouvable => 'Segment introuvable';

  @override
  String get segmentIntrouvableMessage => 'Il a peut-être été supprimé.';

  @override
  String get supprimerSegmentTitre => 'Supprimer ce segment ?';

  @override
  String get supprimerSegmentMessage =>
      'Les contacts du segment ne sont pas supprimés.';

  @override
  String get creerModele => 'Créer un modèle';

  @override
  String get nouveauModele => 'Nouveau modèle';

  @override
  String get modifierModele => 'Modifier le modèle';

  @override
  String modifieLe(String date) {
    return 'Modifié le $date';
  }

  @override
  String objetDuMessage(String objet) {
    return 'Objet : $objet';
  }

  @override
  String get nomModele => 'Nom du modèle';

  @override
  String get objetMessage => 'Objet du message';

  @override
  String get contenu => 'Contenu';

  @override
  String get apercu => 'Aperçu';

  @override
  String get contenuHtml => 'Contenu en HTML';

  @override
  String variablesAide(String exemple) {
    return 'Texte de remplacement si l’information manque : $exemple';
  }

  @override
  String get insererVariable => 'Insérer une variable';

  @override
  String variableInconnue(String nom) {
    return 'La variable $nom n’existe pas.';
  }

  @override
  String get accoladesOuvertes =>
      'Une variable est mal fermée : il faut deux accolades de chaque côté.';

  @override
  String get titre => 'Titre';

  @override
  String get paragraphe => 'Paragraphe';

  @override
  String get gras => 'Gras';

  @override
  String get liste => 'Liste';

  @override
  String get lien => 'Lien';

  @override
  String get bouton => 'Bouton';

  @override
  String get image => 'Image';

  @override
  String get descriptionImage => 'Description de l’image';

  @override
  String get votreTexte => 'Votre texte';

  @override
  String get contactComplet => 'Contact complet';

  @override
  String get contactIncomplet => 'Informations manquantes';

  @override
  String get versionTexte => 'Version texte';

  @override
  String get sansObjet => 'Sans objet';

  @override
  String apercuPour(String email) {
    return 'À $email';
  }

  @override
  String get piedMessage => 'IN AFRICA. Se désabonner';

  @override
  String get champsACorriger => 'Corrigez les champs signalés.';

  @override
  String get modeleEnregistre => 'Modèle enregistré.';

  @override
  String get modeleSupprime => 'Modèle supprimé.';

  @override
  String get modeleIntrouvable => 'Modèle introuvable';

  @override
  String get modeleIntrouvableMessage => 'Il a peut-être été supprimé.';

  @override
  String get supprimerModeleTitre => 'Supprimer ce modèle ?';

  @override
  String get supprimerModeleMessage =>
      'Les campagnes déjà envoyées ne changent pas.';

  @override
  String get roleAdministrateur => 'Administrateur';

  @override
  String get roleGestionnaire => 'Gestionnaire';

  @override
  String get roleAnalyste => 'Analyste';

  @override
  String get codeTitre => 'Code de vérification';

  @override
  String get codeAide =>
      'Entrez le code à 6 chiffres de votre application d’authentification.';

  @override
  String get code => 'Code';

  @override
  String get codeSixChiffres => 'Entrez les 6 chiffres du code.';

  @override
  String get codeRefuse => 'Ce code n’est pas valide.';

  @override
  String get tropDEssais =>
      'Trop d’essais. Attendez quelques minutes avant de réessayer.';

  @override
  String get doubleAuth => 'Double authentification';

  @override
  String get doubleAuthCle =>
      'Ajoutez cette clé dans votre application d’authentification, puis entrez le code affiché.';

  @override
  String get activer => 'Activer';

  @override
  String get desactiver => 'Désactiver';

  @override
  String get copier => 'Copier';

  @override
  String get copie => 'Copié.';

  @override
  String get desactiverDoubleAuthTitre =>
      'Désactiver la double authentification ?';

  @override
  String get desactiverDoubleAuthMessage =>
      'Votre mot de passe suffira pour vous connecter.';

  @override
  String get consentementException => 'Exception';

  @override
  String get exceptionClient => 'Exception : client existant';

  @override
  String get exceptionImpersonnelle =>
      'Exception : adresse générale (contact@…)';

  @override
  String get justification => 'Justification';

  @override
  String get justificationAide =>
      'Par exemple : le numéro de la facture ou l’origine de l’adresse.';

  @override
  String get motif => 'Motif';

  @override
  String get enregistrerDesabonnement => 'Enregistrer un désabonnement';

  @override
  String get desabonner => 'Désabonner';

  @override
  String get desabonnerTitre => 'Désabonner ce contact ?';

  @override
  String get desabonnerMessage =>
      'Cette personne ne recevra plus aucune campagne. Vous ne pourrez pas annuler.';

  @override
  String get desabonnementEnregistre => 'Désabonnement enregistré.';

  @override
  String get adressesBloquees => 'Adresses bloquées';

  @override
  String get aucuneAdresseBloquee => 'Aucune adresse bloquée';

  @override
  String get bloquer => 'Bloquer';

  @override
  String get bloquerAdresseTitre => 'Bloquer une adresse';

  @override
  String get bloquerAdresseMessage =>
      'Elle ne recevra plus aucune campagne. Vous ne pourrez pas annuler.';

  @override
  String adresseBloquee(String email) {
    return '$email est bloquée.';
  }

  @override
  String get exporterTout => 'Exporter tous les contacts';

  @override
  String get exporterResultats => 'Exporter ces résultats';

  @override
  String get contactsExportes => 'Contacts exportés.';

  @override
  String dateEtHeure(String date, String heure) {
    return '$date à $heure';
  }

  @override
  String get campagne => 'Campagne';

  @override
  String get creerCampagne => 'Créer une campagne';

  @override
  String get nouvelleCampagne => 'Nouvelle campagne';

  @override
  String get modifierCampagne => 'Modifier la campagne';

  @override
  String get nomCampagne => 'Nom de la campagne';

  @override
  String get modele => 'Modèle';

  @override
  String get destinataires => 'Destinataires';

  @override
  String get tousLesContacts => 'Tous les contacts';

  @override
  String get segmentSupprimeChoisi => 'Segment supprimé';

  @override
  String get modeleSupprimeChoisi => 'Modèle supprimé';

  @override
  String get rythmeEnvoi => 'Rythme d’envoi';

  @override
  String get parLot => 'Messages par lot';

  @override
  String get pauseMinutes => 'Pause (minutes)';

  @override
  String rythme(String messages, String minutes) {
    return '$messages messages, puis $minutes min de pause';
  }

  @override
  String get limiteEnvoi => 'Limite d’envoi';

  @override
  String messagesParHeure(String messages) {
    return '$messages messages par heure';
  }

  @override
  String nombreEntre(String min, String max) {
    return 'Entrez un nombre entre $min et $max.';
  }

  @override
  String get campagneEnregistree => 'Campagne enregistrée.';

  @override
  String get campagneSansModele =>
      'Une campagne envoie un modèle : créez en un d’abord.';

  @override
  String get campagneNonModifiable => 'Cette campagne ne se modifie plus';

  @override
  String get campagneNonModifiableMessage =>
      'Seul un brouillon peut être modifié.';

  @override
  String get campagneIntrouvable => 'Campagne introuvable';

  @override
  String get campagneIntrouvableMessage => 'Elle a peut-être été supprimée.';

  @override
  String get supprimerCampagneTitre => 'Supprimer cette campagne ?';

  @override
  String get supprimerCampagneMessage =>
      'Le brouillon sera supprimé. Le modèle et le segment sont conservés.';

  @override
  String get campagneSupprimee => 'Campagne supprimée.';

  @override
  String get etatBrouillon => 'Brouillon';

  @override
  String get etatProgrammee => 'Programmée';

  @override
  String get etatEnCours => 'En cours';

  @override
  String get etatEnPause => 'En pause';

  @override
  String get etatTerminee => 'Terminée';

  @override
  String get etatAnnulee => 'Arrêtée';

  @override
  String get envoiEnAttente => 'En attente';

  @override
  String get envoiEnvoye => 'Envoyé';

  @override
  String get envoiRebond => 'Rebond';

  @override
  String get envoiIgnore => 'Non envoyé';

  @override
  String get envoiAnnule => 'Annulé';

  @override
  String departLe(String date) {
    return 'Départ le $date';
  }

  @override
  String traitesSur(int traites, int total) {
    final intl.NumberFormat traitesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String traitesString = traitesNumberFormat.format(traites);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$traitesString sur $totalString destinataires traités';
  }

  @override
  String envoyesLe(int nombre, String date) {
    final intl.NumberFormat nombreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nombreString = nombreNumberFormat.format(nombre);

    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombreString envoyés',
      one: '$nombreString envoyé',
      zero: 'Aucun envoi',
    );
    return '$_temp0, lancée le $date';
  }

  @override
  String get resume => 'Résumé';

  @override
  String get dernierTest => 'Dernier test';

  @override
  String get lanceeLe => 'Lancée le';

  @override
  String get termineeLe => 'Terminée le';

  @override
  String get annuleeLe => 'Arrêtée le';

  @override
  String get envoyer => 'Envoyer';

  @override
  String get envoyerTest => 'Envoyer un test';

  @override
  String get testAdresses => 'Adresses, séparées par des virgules';

  @override
  String get testMaximum => 'Cinq adresses au plus.';

  @override
  String testEnvoye(String adresses) {
    return 'Test envoyé à $adresses.';
  }

  @override
  String get lancer => 'Lancer';

  @override
  String get programmer => 'Programmer';

  @override
  String get lancerTitre => 'Lancer la campagne ?';

  @override
  String lancerMessage(int joignables) {
    final intl.NumberFormat joignablesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String joignablesString = joignablesNumberFormat.format(joignables);

    String _temp0 = intl.Intl.pluralLogic(
      joignables,
      locale: localeName,
      other: '$joignablesString contacts recevront ce message.',
      one: '$joignablesString contact recevra ce message.',
    );
    return '$_temp0 Un message parti ne peut pas être rattrapé.';
  }

  @override
  String get sansTest => 'Aucun test n’a été envoyé avec le contenu actuel.';

  @override
  String get lancerMaintenant => 'Maintenant';

  @override
  String get lancerPlusTard => 'Plus tard';

  @override
  String get choisirDate => 'Choisir la date et l’heure';

  @override
  String get dateFuture => 'Choisissez une date à venir.';

  @override
  String get campagneLancee => 'Campagne lancée.';

  @override
  String get campagneProgrammee => 'Campagne programmée.';

  @override
  String get lancementSansModele =>
      'Le modèle a été supprimé. Modifiez la campagne pour en choisir un autre.';

  @override
  String get lancementSansSegment =>
      'Le segment a été supprimé. Modifiez la campagne pour en choisir un autre.';

  @override
  String get lancementSansContact =>
      'Aucun contact de ce segment ne peut recevoir le message.';

  @override
  String get suspendre => 'Mettre en pause';

  @override
  String get reprendre => 'Reprendre';

  @override
  String get arreterEnvoi => 'Arrêter l’envoi';

  @override
  String get annulerEnvoiTitre => 'Arrêter l’envoi ?';

  @override
  String get annulerEnvoiMessage =>
      'Les messages en attente ne partiront pas, et vous ne pourrez pas reprendre. Pour une interruption, mettez plutôt en pause.';

  @override
  String get envoiArrete => 'Envoi arrêté.';

  @override
  String get envoiSuspendu => 'Envoi en pause.';

  @override
  String get envoiRepris => 'Envoi repris.';

  @override
  String get annulerProgrammation => 'Annuler la programmation';

  @override
  String get programmationAnnulee => 'La campagne est de nouveau un brouillon.';

  @override
  String get aucunDestinataire => 'Aucun destinataire dans cet état.';

  @override
  String get aClique => 'A cliqué';

  @override
  String get statEnvoyes => 'Envoyés';

  @override
  String get statClics => 'Clics';

  @override
  String get statDesabonnements => 'Désabonnements';

  @override
  String get statRebonds => 'Rebonds';

  @override
  String get statPlaintes => 'Plaintes';

  @override
  String get statOuvertures => 'Ouvertures';

  @override
  String dontRemis(int nombre) {
    final intl.NumberFormat nombreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nombreString = nombreNumberFormat.format(nombre);

    return 'dont $nombreString remis';
  }

  @override
  String partDesRemis(String taux) {
    return '$taux des remis';
  }

  @override
  String partDesEnvoyes(String taux) {
    return '$taux des envoyés';
  }

  @override
  String get indicatif => 'Indicatif';

  @override
  String get toutVoir => 'Tout voir';

  @override
  String get campagnesRecentes => 'Campagnes récentes';

  @override
  String get derniersTrenteJours => '30 derniers jours';

  @override
  String get periodeMois => '30 jours';

  @override
  String get periodeTrimestre => '90 jours';

  @override
  String get periodeAnnee => '12 mois';

  @override
  String get tauxClicTitre => 'Taux de clic par campagne';

  @override
  String get detailCampagnes => 'Détail par campagne';

  @override
  String get plaintesASurveiller => 'Plaintes à surveiller';

  @override
  String get plaintesGraves => 'Trop de plaintes';

  @override
  String plaintesAide(String taux) {
    return '$taux des messages remis ont été signalés comme indésirables. Restez sous 0,1 %.';
  }

  @override
  String get utilisateurs => 'Utilisateurs';

  @override
  String get inviter => 'Inviter';

  @override
  String get inviterTitre => 'Inviter une personne';

  @override
  String get invitationEnvoyee => 'Invitation envoyée.';

  @override
  String get nomComplet => 'Nom complet';

  @override
  String get votreCompte => 'Votre compte';

  @override
  String get compteActif => 'Compte actif';

  @override
  String get compteDesactive => 'Désactivé';

  @override
  String get compteModifie => 'Compte modifié.';

  @override
  String get compteExistant => 'Un compte utilise déjà cette adresse.';

  @override
  String get dernierAdministrateur =>
      'Il doit rester au moins un administrateur actif.';

  @override
  String get roleAdministrateurDetail => 'Tous les droits';

  @override
  String get roleGestionnaireDetail => 'Contacts et campagnes';

  @override
  String get roleAnalysteDetail => 'Statistiques seulement';

  @override
  String get domaines => 'Domaines d’envoi';

  @override
  String get domaine => 'Domaine';

  @override
  String get domaineAide => 'Par exemple : news.votredomaine.com';

  @override
  String get domaineInvalide =>
      'Entrez un domaine, par exemple news.votredomaine.com.';

  @override
  String get domaineExistant => 'Ce domaine est déjà dans la liste.';

  @override
  String get ajouterDomaine => 'Ajouter un domaine';

  @override
  String get aucunDomaine =>
      'Aucun domaine. Ajoutez-en un pour envoyer des campagnes.';

  @override
  String get aConfigurer => 'À configurer';

  @override
  String get verifie => 'Vérifié';

  @override
  String get dnsAide =>
      'À créer chez l’hébergeur du domaine. La prise en compte peut demander quelques heures.';

  @override
  String get supprimerDomaineTitre => 'Supprimer ce domaine ?';

  @override
  String get supprimerDomaineMessage =>
      'Blast n’enverra plus de messages depuis ce domaine.';

  @override
  String get domaineSupprime => 'Domaine supprimé.';

  @override
  String get journal => 'Journal d’audit';

  @override
  String get journalVide => 'Aucune action de ce type.';

  @override
  String get actualiser => 'Actualiser';

  @override
  String get action => 'Action';

  @override
  String auteurEtDate(String auteur, String date) {
    return '$auteur, le $date';
  }

  @override
  String get auditConnexion => 'Connexion';

  @override
  String get auditContactEnregistre => 'Contact enregistré';

  @override
  String get auditContactSupprime => 'Contact supprimé';

  @override
  String get auditContactDesabonne => 'Contact désabonné';

  @override
  String get auditConfirmationDemandee => 'Confirmation demandée';

  @override
  String get auditAdresseBloquee => 'Adresse bloquée';

  @override
  String get auditContactsImportes => 'Contacts importés';

  @override
  String get auditContactsExportes => 'Contacts exportés';

  @override
  String get auditSegmentEnregistre => 'Segment enregistré';

  @override
  String get auditSegmentSupprime => 'Segment supprimé';

  @override
  String get auditModeleEnregistre => 'Modèle enregistré';

  @override
  String get auditModeleSupprime => 'Modèle supprimé';

  @override
  String get auditCampagneEnregistree => 'Campagne enregistrée';

  @override
  String get auditCampagneSupprimee => 'Campagne supprimée';

  @override
  String get auditCampagneTestee => 'Test envoyé';

  @override
  String get auditCampagneLancee => 'Campagne lancée';

  @override
  String get auditCampagneProgrammee => 'Campagne programmée';

  @override
  String get auditCampagneSuspendue => 'Campagne mise en pause';

  @override
  String get auditCampagneReprise => 'Campagne reprise';

  @override
  String get auditCampagneAnnulee => 'Campagne arrêtée';

  @override
  String get auditUtilisateurInvite => 'Utilisateur invité';

  @override
  String get auditUtilisateurModifie => 'Utilisateur modifié';

  @override
  String get auditDomaineAjoute => 'Domaine ajouté';

  @override
  String get auditDomaineSupprime => 'Domaine supprimé';

  @override
  String get demandeExpiree =>
      'Le délai est dépassé. Entrez de nouveau votre mot de passe.';

  @override
  String get envoiEchec => 'Échec';

  @override
  String get domaineNonVerifie =>
      'Le domaine d’envoi n’est pas vérifié. Un administrateur doit le configurer.';

  @override
  String get envoiImpossible =>
      'Le serveur mail ne répond pas. Réessayez dans quelques minutes.';

  @override
  String get campagneDepassee =>
      'La campagne a changé entre-temps. Vérifiez son état.';

  @override
  String get envoyerLien => 'Envoyer un lien pour changer le mot de passe';

  @override
  String get lienEnvoye => 'Lien envoyé';

  @override
  String get comparaison => 'Comparaison';

  @override
  String get comparerPar => 'Comparer par';

  @override
  String get mesure => 'Mesure';

  @override
  String get segment => 'Segment';

  @override
  String nombreSur(int nombre, int total) {
    final intl.NumberFormat nombreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nombreString = nombreNumberFormat.format(nombre);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$nombreString sur $totalString';
  }

  @override
  String get historique => 'Historique';

  @override
  String get aucunMessageRecu => 'Aucun message reçu';

  @override
  String get statRecus => 'Reçus';

  @override
  String get evenementEnvoye => 'Message envoyé';

  @override
  String get evenementOuvert => 'Message ouvert';

  @override
  String get evenementClique => 'Lien ouvert';

  @override
  String get evenementConsulte => 'Document consulté';

  @override
  String get evenementRebond => 'Message revenu';

  @override
  String get evenementPlainte => 'Signalé comme indésirable';

  @override
  String get evenementDesabonne => 'Désabonnement';

  @override
  String get messageVide => 'Message vide';

  @override
  String get messageHtml => 'HTML';

  @override
  String get copierModele => 'Copier un modèle';

  @override
  String get ajouterBloc => 'Ajouter un bloc';

  @override
  String get ajouterApres => 'Ajouter après';

  @override
  String get blocSupprime => 'Bloc supprimé.';

  @override
  String get retablir => 'Rétablir';

  @override
  String get monter => 'Monter';

  @override
  String get descendre => 'Descendre';

  @override
  String get dupliquer => 'Dupliquer';

  @override
  String get texte => 'Texte';

  @override
  String get imageEtTexte => 'Image et texte';

  @override
  String get separateur => 'Trait';

  @override
  String get espace => 'Espace';

  @override
  String get italique => 'Italique';

  @override
  String get adresseLien => 'Adresse du lien';

  @override
  String get lienInvalide =>
      'Entrez une adresse complète, par exemple https://inafrica.tech.';

  @override
  String get texteBouton => 'Texte du bouton';

  @override
  String get texteBoutonManquant => 'Écrivez le texte du bouton.';

  @override
  String get variableIncorrecte => 'Une variable est mal écrite.';

  @override
  String get documentAChoisir => 'Choisissez un document.';

  @override
  String get ouvrirDocument => 'Ouvrir le document';

  @override
  String get aGauche => 'À gauche';

  @override
  String get auCentre => 'Au centre';

  @override
  String get aDroite => 'À droite';

  @override
  String get imageAGauche => 'Image à gauche';

  @override
  String get imageADroite => 'Image à droite';

  @override
  String get petit => 'Petit';

  @override
  String get moyen => 'Moyen';

  @override
  String get grand => 'Grand';

  @override
  String get choisirImage => 'Choisir une image';

  @override
  String get changerImage => 'Changer l’image';

  @override
  String get imageRefusee =>
      'Cette image n’a pas pu être ajoutée. Choisissez un fichier PNG ou JPEG.';

  @override
  String get fichierTropLourd => 'Ce fichier dépasse 10 Mo.';

  @override
  String get passerEnHtml => 'Passer en HTML';

  @override
  String get passerEnHtmlTitre => 'Passer en HTML ?';

  @override
  String get passerEnHtmlMessage =>
      'Ce message ne pourra plus être modifié par blocs.';

  @override
  String get documents => 'Documents';

  @override
  String get document => 'Document';

  @override
  String get documentsVideTitre => 'Aucun document';

  @override
  String get documentsVideMessage =>
      'Un document confidentiel ne part pas par e-mail : ses destinataires l’ouvrent avec un code.';

  @override
  String get ajouterDocument => 'Ajouter un document';

  @override
  String get modifierDocument => 'Modifier le document';

  @override
  String get nomDocument => 'Nom du document';

  @override
  String get disponibleJusquau => 'Disponible jusqu’au';

  @override
  String get retirerDate => 'Retirer la date';

  @override
  String get sansLimite => 'Sans limite';

  @override
  String get fichierAChoisir => 'Choisissez un fichier.';

  @override
  String get documentRefuse =>
      'Ce fichier n’est pas accepté. Choisissez un PDF, une image ou un document Office récent.';

  @override
  String get envoiFichier => 'Envoi du fichier';

  @override
  String ajouteLe(String date) {
    return 'Ajouté le $date';
  }

  @override
  String lecteursSur(int lecteurs, int total) {
    final intl.NumberFormat lecteursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String lecteursString = lecteursNumberFormat.format(lecteurs);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    String _temp0 = intl.Intl.pluralLogic(
      lecteurs,
      locale: localeName,
      other: '$lecteursString personnes',
      one: '$lecteursString personne',
    );
    return 'Ouvert par $_temp0 sur $totalString';
  }

  @override
  String get expire => 'Expiré';

  @override
  String get documentExpire =>
      'Ce document a expiré : ses destinataires ne peuvent plus l’ouvrir.';

  @override
  String get fichier => 'Fichier';

  @override
  String get taille => 'Taille';

  @override
  String get ajoute => 'Ajouté le';

  @override
  String kilooctets(String nombre) {
    return '$nombre Ko';
  }

  @override
  String megaoctets(String nombre) {
    return '$nombre Mo';
  }

  @override
  String get copierLien => 'Copier le lien';

  @override
  String get consultations => 'Consultations';

  @override
  String get supprimerDocumentTitre => 'Supprimer ce document ?';

  @override
  String get supprimerDocumentMessage =>
      'Le fichier sera effacé et les liens déjà envoyés ne s’ouvriront plus.';

  @override
  String get documentSupprime => 'Document supprimé.';

  @override
  String get documentIntrouvable => 'Document introuvable';

  @override
  String get auditDocumentAjoute => 'Document ajouté';

  @override
  String get auditDocumentModifie => 'Document modifié';

  @override
  String get auditDocumentSupprime => 'Document supprimé';

  @override
  String get auditDocumentConsulte => 'Document consulté';
}
