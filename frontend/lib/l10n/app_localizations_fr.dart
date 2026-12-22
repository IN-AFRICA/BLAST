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
      'Un contact par ligne, avec les titres des colonnes sur la première ligne. Seule l’adresse e-mail est obligatoire. Pour un classeur Excel, la première feuille est lue.';

  @override
  String importFichierLimites(int mo, int lignes) {
    final intl.NumberFormat moNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String moString = moNumberFormat.format(mo);
    final intl.NumberFormat lignesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String lignesString = lignesNumberFormat.format(lignes);

    return 'CSV ou Excel (.xlsx), $moString Mo et $lignesString lignes au maximum.';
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
  String get importColonnesAide =>
      'Pour chaque information, choisissez la colonne du fichier qui la contient.';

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
  String get consentementNonDetail =>
      'Les contacts seront importés, mais aucune campagne ne leur sera envoyée.';

  @override
  String get consentementOui => 'Oui, et je peux le prouver';

  @override
  String get consentementOuiDetail =>
      'La même preuve sera enregistrée pour tous les contacts du fichier.';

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
  String get importAvecConsentement =>
      'La preuve du consentement est enregistrée sur chaque fiche.';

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
  String get contactSansConsentement =>
      'Ce contact ne recevra aucune campagne.';

  @override
  String get contactAvecConsentement =>
      'La preuve sera enregistrée sur la fiche.';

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
  String get nomModeleAide =>
      'Pour vous repérer, jamais montré aux destinataires.';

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
    return 'Après une variable, une barre donne le texte à écrire si l’information manque : $exemple';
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
  String get piedMessageAide =>
      'L’émetteur et le lien de désabonnement sont ajoutés à chaque message.';

  @override
  String get modeleInvalide => 'Corrigez les champs signalés.';

  @override
  String get modificationsNonEnregistrees => 'Modifications non enregistrées';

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
}
