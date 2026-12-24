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
  String get parametres => 'Settings';

  @override
  String get langue => 'Language';

  @override
  String get langueAppareil => 'Device language';

  @override
  String get langueEnregistree => 'Language saved.';

  @override
  String get annuler => 'Cancel';

  @override
  String get developpement => 'Development';

  @override
  String get confidentialite => 'Privacy';

  @override
  String get designSystem => 'Design system';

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
  String get segmentsVideTitre => 'No segments';

  @override
  String get campagnesVideTitre => 'No campaigns';

  @override
  String get modelesVideTitre => 'No templates';

  @override
  String get statistiquesVideTitre => 'No statistics';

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
      'Forgot your password? Contact an administrator.';

  @override
  String get seDeconnecter => 'Sign out';

  @override
  String get deconnexionTitre => 'Sign out?';

  @override
  String get deconnexionEnCours => 'Signing out';

  @override
  String get rechercherContact => 'Search contacts';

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
      zero: 'No contacts',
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

    return '$debutString to $finString of $totalString';
  }

  @override
  String get pagePrecedente => 'Previous page';

  @override
  String get pageSuivante => 'Next page';

  @override
  String get tous => 'Show all';

  @override
  String get effacerFiltres => 'Clear filters';

  @override
  String get aucunResultat => 'No results';

  @override
  String get chargement => 'Loading';

  @override
  String get chargementImpossible => 'Could not load';

  @override
  String get chargementImpossibleMessage =>
      'Check your connection and try again.';

  @override
  String get reessayer => 'Try again';

  @override
  String get contact => 'Contact';

  @override
  String get statut => 'Status';

  @override
  String get statutActif => 'Active';

  @override
  String get statutDesabonne => 'Unsubscribed';

  @override
  String get statutRebond => 'Bounced';

  @override
  String get statutPlainte => 'Complaint';

  @override
  String get consentement => 'Consent';

  @override
  String get consentementRecu => 'Given';

  @override
  String get consentementAConfirmer => 'To be confirmed';

  @override
  String get consentementManquant => 'Missing';

  @override
  String get consentementRetire => 'Withdrawn';

  @override
  String consentementValeur(String etat) {
    return 'Consent: $etat';
  }

  @override
  String get entreprise => 'Company';

  @override
  String get poste => 'Job title';

  @override
  String get secteur => 'Industry';

  @override
  String get tailleEntreprise => 'Company size';

  @override
  String get categorie => 'Category';

  @override
  String get ville => 'City';

  @override
  String get province => 'Province';

  @override
  String get pays => 'Country';

  @override
  String get centreInteret => 'Interest';

  @override
  String get centresInteret => 'Interests';

  @override
  String get activite => 'Work';

  @override
  String get localisation => 'Location';

  @override
  String get etat => 'State';

  @override
  String get date => 'Date';

  @override
  String get canal => 'Channel';

  @override
  String get texteAccepte => 'Accepted text';

  @override
  String get dateRetrait => 'Withdrawal date';

  @override
  String get nonRenseigne => 'Not provided';

  @override
  String get ficheContact => 'Contact details';

  @override
  String get contactIntrouvable => 'Contact not found';

  @override
  String get contactIntrouvableMessage => 'It may have been deleted.';

  @override
  String get blocageDesabonne =>
      'Will not receive any campaign: this person has unsubscribed.';

  @override
  String get blocageRebond =>
      'Will not receive any campaign: messages to this address bounce.';

  @override
  String get blocagePlainte =>
      'Will not receive any campaign: a message was reported as spam.';

  @override
  String get blocageSansConsentement =>
      'Will not receive any campaign: no consent on record.';

  @override
  String get blocageAConfirmer =>
      'Will not receive any campaign: the sign-up is not confirmed yet.';

  @override
  String get confirmation => 'Confirmation';

  @override
  String get demandePrevue => 'The request is about to be sent';

  @override
  String demandeEnvoyee(String date) {
    return 'Requested on $date';
  }

  @override
  String get demanderConfirmation => 'Ask for confirmation';

  @override
  String get demanderDeConfirmer => 'Ask for confirmation by email';

  @override
  String get confirmationNonDemandee => 'Not requested';

  @override
  String get accepterSansConfirmation => 'Accept without confirmation';

  @override
  String get accepterSansConfirmationTitre => 'Accept without confirmation?';

  @override
  String get accepterSansConfirmationMessage =>
      'This person will receive your campaigns without having confirmed their subscription.';

  @override
  String get accepter => 'Accept';

  @override
  String get blocageConsentementRetire =>
      'Will not receive any campaign: consent was withdrawn.';

  @override
  String get importer => 'Import';

  @override
  String get importerContacts => 'Import contacts';

  @override
  String etapeSur(int etape, int total) {
    final intl.NumberFormat etapeNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String etapeString = etapeNumberFormat.format(etape);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Step $etapeString of $totalString';
  }

  @override
  String get importFichierTitre => 'Choose a file';

  @override
  String get importFichierAide =>
      'One row per contact, with column titles first. Only the email address is required.';

  @override
  String importFichierLimites(int mo, int lignes) {
    final intl.NumberFormat moNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String moString = moNumberFormat.format(mo);
    final intl.NumberFormat lignesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String lignesString = lignesNumberFormat.format(lignes);

    return 'CSV or Excel (.xlsx, first sheet), up to $moString MB and $lignesString rows.';
  }

  @override
  String get choisirFichier => 'Choose a file';

  @override
  String fichierTropGros(int mo) {
    final intl.NumberFormat moNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String moString = moNumberFormat.format(mo);

    return 'This file is larger than $moString MB. Split it into several files.';
  }

  @override
  String fichierTropDeLignes(int lignes) {
    final intl.NumberFormat lignesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String lignesString = lignesNumberFormat.format(lignes);

    return 'This file has more than $lignesString rows. Split it into several files.';
  }

  @override
  String get fichierVide => 'This file contains no contacts.';

  @override
  String get fichierAncienExcel =>
      'This older Excel format (.xls) is not supported. Save the workbook as .xlsx or CSV.';

  @override
  String get fichierIllisible =>
      'This file could not be read. Choose a CSV or Excel (.xlsx) file.';

  @override
  String get importColonnesTitre => 'Match the columns';

  @override
  String fichierLu(String nom, int lignes) {
    final intl.NumberFormat lignesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String lignesString = lignesNumberFormat.format(lignes);

    String _temp0 = intl.Intl.pluralLogic(
      lignes,
      locale: localeName,
      other: '$lignesString rows',
      one: '$lignesString row',
    );
    return '$nom: $_temp0';
  }

  @override
  String get nePasImporter => 'Do not import';

  @override
  String colonneNumero(int numero) {
    final intl.NumberFormat numeroNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numeroString = numeroNumberFormat.format(numero);

    return 'Column $numeroString';
  }

  @override
  String exemple(String valeur) {
    return 'Example: $valeur';
  }

  @override
  String get colonneEmailObligatoire => 'Choose the address column.';

  @override
  String get prenom => 'First name';

  @override
  String get nom => 'Name';

  @override
  String get retour => 'Back';

  @override
  String get continuer => 'Continue';

  @override
  String get verifier => 'Check';

  @override
  String get consentementQuestion =>
      'Have these people agreed to receive your emails?';

  @override
  String get consentementNon => 'No, or I don’t know';

  @override
  String get consentementNonDetail => 'No campaign will be sent to them.';

  @override
  String get consentementOui => 'Yes, and I can prove it';

  @override
  String get consentementOuiDetail =>
      'Each person will have to confirm by email.';

  @override
  String get dateConsentement => 'Date of consent';

  @override
  String get canalAide => 'For example: website form, trade show, contract.';

  @override
  String get champObligatoire => 'This information is required.';

  @override
  String get importVerificationTitre => 'Check before importing';

  @override
  String get bilan => 'Summary';

  @override
  String get bilanNouveaux => 'New contacts to import';

  @override
  String get rejetEmailManquant => 'Missing address';

  @override
  String get rejetEmailInvalide => 'Invalid address';

  @override
  String get rejetDoublon => 'Duplicate in the file';

  @override
  String get rejetDejaPresent => 'Already in Blast, left unchanged';

  @override
  String get premiersContacts => 'First contacts';

  @override
  String get lignesIgnorees => 'Skipped rows';

  @override
  String ligneRejetee(int numero, String email, String raison) {
    final intl.NumberFormat numeroNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numeroString = numeroNumberFormat.format(numero);

    return 'Row $numeroString, $email: $raison';
  }

  @override
  String ligneRejeteeVide(int numero, String raison) {
    final intl.NumberFormat numeroNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String numeroString = numeroNumberFormat.format(numero);

    return 'Row $numeroString: $raison';
  }

  @override
  String autresLignes(int nombre) {
    final intl.NumberFormat nombreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nombreString = nombreNumberFormat.format(nombre);

    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: 'and $nombreString more rows.',
      one: 'and $nombreString more row.',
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
      other: 'Import $nombreString contacts',
      one: 'Import $nombreString contact',
      zero: 'No contacts to import',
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
      other: '$nombreString contacts imported',
      one: '$nombreString contact imported',
    );
    return '$_temp0';
  }

  @override
  String get importSansConsentement =>
      'Without proof of consent, these contacts will not receive any campaign.';

  @override
  String get importerAutreFichier => 'Import another file';

  @override
  String get voirContacts => 'View contacts';

  @override
  String get ajouter => 'Add';

  @override
  String get modifier => 'Edit';

  @override
  String get supprimer => 'Delete';

  @override
  String get enregistrer => 'Save';

  @override
  String get nouveauContact => 'New contact';

  @override
  String get modifierContact => 'Edit contact';

  @override
  String get identite => 'Identity';

  @override
  String get autreCentreInteret => 'Other interest';

  @override
  String get consentementQuestionContact =>
      'Has this person agreed to receive your emails?';

  @override
  String get contactAConfirmer => 'This person will have to confirm by email.';

  @override
  String get contactSansConsentement =>
      'This contact will not receive any campaign.';

  @override
  String get adresseDejaUtilisee => 'Another contact already has this address.';

  @override
  String get contactEnregistre => 'Contact saved.';

  @override
  String get contactSupprime => 'Contact deleted.';

  @override
  String get operationImpossible =>
      'The operation did not complete. Check your connection and try again.';

  @override
  String get abandonnerTitre => 'Discard changes?';

  @override
  String get abandonnerMessage => 'The information you entered will be lost.';

  @override
  String get abandonner => 'Discard';

  @override
  String get supprimerContactTitre => 'Delete this contact?';

  @override
  String get supprimerContactMessage =>
      'The contact will be permanently deleted. If the address is unsubscribed, reported or bouncing, it will stay blocked.';

  @override
  String get creer => 'Create';

  @override
  String get creerSegment => 'Create a segment';

  @override
  String get nouveauSegment => 'New segment';

  @override
  String get modifierSegment => 'Edit segment';

  @override
  String get nomSegment => 'Segment name';

  @override
  String get nomSegmentObligatoire => 'Give this segment a name.';

  @override
  String get segmentContactsQui => 'Contacts in this segment';

  @override
  String get remplissent => 'They match';

  @override
  String get liaisonToutes => 'AND: all of these conditions';

  @override
  String get liaisonAuMoinsUne => 'OR: at least one condition';

  @override
  String get liaisonAucune => 'EXCEPT: no condition';

  @override
  String get liaisonEt => 'and';

  @override
  String get liaisonOu => 'or';

  @override
  String get condition => 'Condition';

  @override
  String get groupe => 'Group';

  @override
  String get retirerCondition => 'Remove condition';

  @override
  String get retirerGroupe => 'Remove group';

  @override
  String get groupeVide => 'Add at least one condition.';

  @override
  String get information => 'Information';

  @override
  String get estLUnDe => 'Is one of';

  @override
  String get contient => 'Contains';

  @override
  String get valeurObligatoire => 'Choose at least one value.';

  @override
  String get texteConditionObligatoire => 'Enter some text.';

  @override
  String resumeParmi(String champ, String valeurs) {
    return '$champ: $valeurs';
  }

  @override
  String resumeContient(String champ, String valeurs) {
    return '$champ contains “$valeurs”';
  }

  @override
  String resumeSauf(String regles) {
    return 'except $regles';
  }

  @override
  String resumeTousSauf(String regles) {
    return 'all contacts except $regles';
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
      other: '$joignablesString reachable contacts',
      one: '$joignablesString reachable contact',
      zero: 'No reachable contacts',
    );
    return '$_temp0 of $totalString';
  }

  @override
  String get audienceIncomplete =>
      'Complete the conditions to see the audience.';

  @override
  String get audienceEnCalcul => 'Counting the audience…';

  @override
  String get audienceImpossible => 'The audience could not be counted.';

  @override
  String get segmentEnregistre => 'Segment saved.';

  @override
  String get segmentSupprime => 'Segment deleted.';

  @override
  String get segmentIntrouvable => 'Segment not found';

  @override
  String get segmentIntrouvableMessage => 'It may have been deleted.';

  @override
  String get supprimerSegmentTitre => 'Delete this segment?';

  @override
  String get supprimerSegmentMessage =>
      'The contacts in this segment are not deleted.';

  @override
  String get creerModele => 'Create a template';

  @override
  String get nouveauModele => 'New template';

  @override
  String get modifierModele => 'Edit template';

  @override
  String modifieLe(String date) {
    return 'Edited on $date';
  }

  @override
  String objetDuMessage(String objet) {
    return 'Subject: $objet';
  }

  @override
  String get nomModele => 'Template name';

  @override
  String get objetMessage => 'Message subject';

  @override
  String get contenu => 'Content';

  @override
  String get apercu => 'Preview';

  @override
  String get contenuHtml => 'HTML content';

  @override
  String variablesAide(String exemple) {
    return 'Fallback text when the information is missing: $exemple';
  }

  @override
  String get insererVariable => 'Insert a variable';

  @override
  String variableInconnue(String nom) {
    return 'The variable $nom does not exist.';
  }

  @override
  String get accoladesOuvertes =>
      'A variable is not closed properly: it needs two braces on each side.';

  @override
  String get titre => 'Heading';

  @override
  String get paragraphe => 'Paragraph';

  @override
  String get gras => 'Bold';

  @override
  String get liste => 'List';

  @override
  String get lien => 'Link';

  @override
  String get bouton => 'Button';

  @override
  String get image => 'Image';

  @override
  String get descriptionImage => 'Image description';

  @override
  String get votreTexte => 'Your text';

  @override
  String get contactComplet => 'Complete contact';

  @override
  String get contactIncomplet => 'Missing information';

  @override
  String get versionTexte => 'Text version';

  @override
  String get sansObjet => 'No subject';

  @override
  String apercuPour(String email) {
    return 'To $email';
  }

  @override
  String get piedMessage => 'IN AFRICA. Unsubscribe';

  @override
  String get champsACorriger => 'Fix the highlighted fields.';

  @override
  String get modeleEnregistre => 'Template saved.';

  @override
  String get modeleSupprime => 'Template deleted.';

  @override
  String get modeleIntrouvable => 'Template not found';

  @override
  String get modeleIntrouvableMessage => 'It may have been deleted.';

  @override
  String get supprimerModeleTitre => 'Delete this template?';

  @override
  String get supprimerModeleMessage => 'Campaigns already sent do not change.';

  @override
  String get roleAdministrateur => 'Administrator';

  @override
  String get roleGestionnaire => 'Manager';

  @override
  String get roleAnalyste => 'Analyst';

  @override
  String get codeTitre => 'Verification code';

  @override
  String get codeAide => 'Enter the 6 digit code from your authenticator app.';

  @override
  String get code => 'Code';

  @override
  String get codeSixChiffres => 'Enter the 6 digits of the code.';

  @override
  String get codeRefuse => 'This code is not valid.';

  @override
  String get tropDEssais =>
      'Too many attempts. Wait a few minutes before trying again.';

  @override
  String get doubleAuth => 'Two factor authentication';

  @override
  String get doubleAuthCle =>
      'Add this key to your authenticator app, then enter the code it shows.';

  @override
  String get activer => 'Turn on';

  @override
  String get desactiver => 'Turn off';

  @override
  String get copier => 'Copy';

  @override
  String get copie => 'Copied.';

  @override
  String get desactiverDoubleAuthTitre => 'Turn off two factor authentication?';

  @override
  String get desactiverDoubleAuthMessage =>
      'Your password alone will be enough to sign in.';

  @override
  String get consentementException => 'Exception';

  @override
  String get exceptionClient => 'Exception: existing customer';

  @override
  String get exceptionImpersonnelle => 'Exception: general address (contact@…)';

  @override
  String get justification => 'Justification';

  @override
  String get justificationAide =>
      'For example: the invoice number or where the address comes from.';

  @override
  String get motif => 'Reason';

  @override
  String get enregistrerDesabonnement => 'Record an unsubscribe request';

  @override
  String get desabonner => 'Unsubscribe';

  @override
  String get desabonnerTitre => 'Unsubscribe this contact?';

  @override
  String get desabonnerMessage =>
      'This person will no longer receive any campaign. You cannot undo this.';

  @override
  String get desabonnementEnregistre => 'Unsubscribe request recorded.';

  @override
  String get adressesBloquees => 'Blocked addresses';

  @override
  String get aucuneAdresseBloquee => 'No blocked addresses';

  @override
  String get bloquer => 'Block';

  @override
  String get bloquerAdresseTitre => 'Block an address';

  @override
  String get bloquerAdresseMessage =>
      'It will no longer receive any campaign. You cannot undo this.';

  @override
  String adresseBloquee(String email) {
    return '$email is blocked.';
  }

  @override
  String get exporterTout => 'Export all contacts';

  @override
  String get exporterResultats => 'Export these results';

  @override
  String get contactsExportes => 'Contacts exported.';

  @override
  String dateEtHeure(String date, String heure) {
    return '$date at $heure';
  }

  @override
  String get campagne => 'Campaign';

  @override
  String get creerCampagne => 'Create a campaign';

  @override
  String get nouvelleCampagne => 'New campaign';

  @override
  String get modifierCampagne => 'Edit campaign';

  @override
  String get nomCampagne => 'Campaign name';

  @override
  String get modele => 'Template';

  @override
  String get destinataires => 'Recipients';

  @override
  String get tousLesContacts => 'All contacts';

  @override
  String get segmentSupprimeChoisi => 'Deleted segment';

  @override
  String get modeleSupprimeChoisi => 'Deleted template';

  @override
  String get rythmeEnvoi => 'Sending pace';

  @override
  String get parLot => 'Messages per batch';

  @override
  String get pauseMinutes => 'Pause (minutes)';

  @override
  String rythme(String messages, String minutes) {
    return '$messages messages, then a $minutes min pause';
  }

  @override
  String get limiteEnvoi => 'Sending limit';

  @override
  String messagesParHeure(String messages) {
    return '$messages messages per hour';
  }

  @override
  String nombreEntre(String min, String max) {
    return 'Enter a number between $min and $max.';
  }

  @override
  String get campagneEnregistree => 'Campaign saved.';

  @override
  String get campagneSansModele =>
      'A campaign sends a template: create one first.';

  @override
  String get campagneNonModifiable => 'This campaign can no longer be edited';

  @override
  String get campagneNonModifiableMessage => 'Only a draft can be edited.';

  @override
  String get campagneIntrouvable => 'Campaign not found';

  @override
  String get campagneIntrouvableMessage => 'It may have been deleted.';

  @override
  String get supprimerCampagneTitre => 'Delete this campaign?';

  @override
  String get supprimerCampagneMessage =>
      'The draft will be deleted. The template and the segment are kept.';

  @override
  String get campagneSupprimee => 'Campaign deleted.';

  @override
  String get etatBrouillon => 'Draft';

  @override
  String get etatProgrammee => 'Scheduled';

  @override
  String get etatEnCours => 'Sending';

  @override
  String get etatEnPause => 'Paused';

  @override
  String get etatTerminee => 'Finished';

  @override
  String get etatAnnulee => 'Stopped';

  @override
  String get envoiEnAttente => 'Pending';

  @override
  String get envoiEnvoye => 'Sent';

  @override
  String get envoiRebond => 'Bounced';

  @override
  String get envoiIgnore => 'Not sent';

  @override
  String get envoiAnnule => 'Cancelled';

  @override
  String departLe(String date) {
    return 'Starts on $date';
  }

  @override
  String traitesSur(int traites, int total) {
    final intl.NumberFormat traitesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String traitesString = traitesNumberFormat.format(traites);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$traitesString of $totalString recipients processed';
  }

  @override
  String envoyesLe(int nombre, String date) {
    final intl.NumberFormat nombreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nombreString = nombreNumberFormat.format(nombre);

    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombreString sent',
      one: '$nombreString sent',
      zero: 'None sent',
    );
    return '$_temp0, launched on $date';
  }

  @override
  String get resume => 'Summary';

  @override
  String get dernierTest => 'Last test';

  @override
  String get lanceeLe => 'Launched on';

  @override
  String get termineeLe => 'Finished on';

  @override
  String get annuleeLe => 'Stopped on';

  @override
  String get envoyer => 'Send';

  @override
  String get envoyerTest => 'Send a test';

  @override
  String get testAdresses => 'Addresses, separated by commas';

  @override
  String get testMaximum => 'Five addresses at most.';

  @override
  String testEnvoye(String adresses) {
    return 'Test sent to $adresses.';
  }

  @override
  String get lancer => 'Launch';

  @override
  String get programmer => 'Schedule';

  @override
  String get lancerTitre => 'Launch the campaign?';

  @override
  String lancerMessage(int joignables) {
    final intl.NumberFormat joignablesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String joignablesString = joignablesNumberFormat.format(joignables);

    String _temp0 = intl.Intl.pluralLogic(
      joignables,
      locale: localeName,
      other: '$joignablesString contacts will receive this message.',
      one: '$joignablesString contact will receive this message.',
    );
    return '$_temp0 A message cannot be recalled once sent.';
  }

  @override
  String get sansTest => 'No test has been sent with the current content.';

  @override
  String get lancerMaintenant => 'Now';

  @override
  String get lancerPlusTard => 'Later';

  @override
  String get choisirDate => 'Choose the date and time';

  @override
  String get dateFuture => 'Choose a date in the future.';

  @override
  String get campagneLancee => 'Campaign launched.';

  @override
  String get campagneProgrammee => 'Campaign scheduled.';

  @override
  String get lancementSansModele =>
      'The template was deleted. Edit the campaign to choose another one.';

  @override
  String get lancementSansSegment =>
      'The segment was deleted. Edit the campaign to choose another one.';

  @override
  String get lancementSansContact =>
      'No contact in this segment can receive the message.';

  @override
  String get suspendre => 'Pause';

  @override
  String get reprendre => 'Resume';

  @override
  String get arreterEnvoi => 'Stop sending';

  @override
  String get annulerEnvoiTitre => 'Stop sending?';

  @override
  String get annulerEnvoiMessage =>
      'Pending messages will not be sent, and you cannot resume. For an interruption, pause instead.';

  @override
  String get envoiArrete => 'Sending stopped.';

  @override
  String get envoiSuspendu => 'Sending paused.';

  @override
  String get envoiRepris => 'Sending resumed.';

  @override
  String get annulerProgrammation => 'Cancel schedule';

  @override
  String get programmationAnnulee => 'The campaign is a draft again.';

  @override
  String get aucunDestinataire => 'No recipients in this state.';

  @override
  String get aClique => 'Clicked';

  @override
  String get statEnvoyes => 'Sent';

  @override
  String get statClics => 'Clicks';

  @override
  String get statDesabonnements => 'Unsubscribes';

  @override
  String get statRebonds => 'Bounces';

  @override
  String get statPlaintes => 'Complaints';

  @override
  String get statOuvertures => 'Opens';

  @override
  String dontRemis(int nombre) {
    final intl.NumberFormat nombreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nombreString = nombreNumberFormat.format(nombre);

    return '$nombreString delivered';
  }

  @override
  String partDesRemis(String taux) {
    return '$taux of delivered';
  }

  @override
  String partDesEnvoyes(String taux) {
    return '$taux of sent';
  }

  @override
  String get indicatif => 'Indicative';

  @override
  String get toutVoir => 'View all';

  @override
  String get campagnesRecentes => 'Recent campaigns';

  @override
  String get derniersTrenteJours => 'Last 30 days';

  @override
  String get periodeMois => '30 days';

  @override
  String get periodeTrimestre => '90 days';

  @override
  String get periodeAnnee => '12 months';

  @override
  String get tauxClicTitre => 'Click rate by campaign';

  @override
  String get detailCampagnes => 'Details by campaign';

  @override
  String get plaintesASurveiller => 'Complaints to watch';

  @override
  String get plaintesGraves => 'Too many complaints';

  @override
  String plaintesAide(String taux) {
    return '$taux of delivered messages were reported as spam. Stay under 0.1%.';
  }

  @override
  String get utilisateurs => 'Users';

  @override
  String get inviter => 'Invite';

  @override
  String get inviterTitre => 'Invite someone';

  @override
  String get invitationEnvoyee => 'Invitation sent.';

  @override
  String get nomComplet => 'Full name';

  @override
  String get votreCompte => 'Your account';

  @override
  String get compteActif => 'Account active';

  @override
  String get compteDesactive => 'Deactivated';

  @override
  String get compteModifie => 'Account updated.';

  @override
  String get compteExistant => 'An account already uses this address.';

  @override
  String get dernierAdministrateur =>
      'At least one active administrator must remain.';

  @override
  String get roleAdministrateurDetail => 'Full access';

  @override
  String get roleGestionnaireDetail => 'Contacts and campaigns';

  @override
  String get roleAnalysteDetail => 'Statistics only';

  @override
  String get domaines => 'Sending domains';

  @override
  String get domaine => 'Domain';

  @override
  String get domaineAide => 'For example: news.yourdomain.com';

  @override
  String get domaineInvalide =>
      'Enter a domain, for example news.yourdomain.com.';

  @override
  String get domaineExistant => 'This domain is already in the list.';

  @override
  String get ajouterDomaine => 'Add a domain';

  @override
  String get aucunDomaine => 'No domain. Add one to send campaigns.';

  @override
  String get aConfigurer => 'To set up';

  @override
  String get verifie => 'Verified';

  @override
  String get dnsAide =>
      'Create these with your domain host. It may take a few hours.';

  @override
  String get supprimerDomaineTitre => 'Delete this domain?';

  @override
  String get supprimerDomaineMessage =>
      'Blast will no longer send messages from this domain.';

  @override
  String get domaineSupprime => 'Domain deleted.';

  @override
  String get journal => 'Audit log';

  @override
  String get journalVide => 'No action of this kind.';

  @override
  String get actualiser => 'Refresh';

  @override
  String get action => 'Action';

  @override
  String auteurEtDate(String auteur, String date) {
    return '$auteur, on $date';
  }

  @override
  String get auditConnexion => 'Sign in';

  @override
  String get auditContactEnregistre => 'Contact saved';

  @override
  String get auditContactSupprime => 'Contact deleted';

  @override
  String get auditContactDesabonne => 'Contact unsubscribed';

  @override
  String get auditConfirmationDemandee => 'Confirmation requested';

  @override
  String get auditAdresseBloquee => 'Address blocked';

  @override
  String get auditContactsImportes => 'Contacts imported';

  @override
  String get auditContactsExportes => 'Contacts exported';

  @override
  String get auditSegmentEnregistre => 'Segment saved';

  @override
  String get auditSegmentSupprime => 'Segment deleted';

  @override
  String get auditModeleEnregistre => 'Template saved';

  @override
  String get auditModeleSupprime => 'Template deleted';

  @override
  String get auditCampagneEnregistree => 'Campaign saved';

  @override
  String get auditCampagneSupprimee => 'Campaign deleted';

  @override
  String get auditCampagneTestee => 'Test sent';

  @override
  String get auditCampagneLancee => 'Campaign launched';

  @override
  String get auditCampagneProgrammee => 'Campaign scheduled';

  @override
  String get auditCampagneSuspendue => 'Campaign paused';

  @override
  String get auditCampagneReprise => 'Campaign resumed';

  @override
  String get auditCampagneAnnulee => 'Campaign stopped';

  @override
  String get auditUtilisateurInvite => 'User invited';

  @override
  String get auditUtilisateurModifie => 'User updated';

  @override
  String get auditDomaineAjoute => 'Domain added';

  @override
  String get auditDomaineSupprime => 'Domain deleted';

  @override
  String get demandeExpiree => 'This took too long. Enter your password again.';

  @override
  String get envoiEchec => 'Failed';

  @override
  String get domaineNonVerifie =>
      'The sending domain is not verified. An administrator must set it up.';

  @override
  String get envoiImpossible =>
      'The mail server is not responding. Try again in a few minutes.';

  @override
  String get campagneDepassee =>
      'The campaign has changed in the meantime. Check its status.';

  @override
  String get envoyerLien => 'Send a link to change the password';

  @override
  String get lienEnvoye => 'Link sent';

  @override
  String get comparaison => 'Comparison';

  @override
  String get comparerPar => 'Compare by';

  @override
  String get mesure => 'Measure';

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

    return '$nombreString of $totalString';
  }

  @override
  String get historique => 'History';

  @override
  String get aucunMessageRecu => 'No message received';

  @override
  String get statRecus => 'Received';

  @override
  String get evenementEnvoye => 'Message sent';

  @override
  String get evenementOuvert => 'Message opened';

  @override
  String get evenementClique => 'Link opened';

  @override
  String get evenementConsulte => 'Document viewed';

  @override
  String get evenementRebond => 'Message bounced';

  @override
  String get evenementPlainte => 'Marked as spam';

  @override
  String get evenementDesabonne => 'Unsubscribed';

  @override
  String get messageVide => 'Blank message';

  @override
  String get messageHtml => 'HTML';

  @override
  String get copierModele => 'Copy a template';

  @override
  String get ajouterBloc => 'Add a block';

  @override
  String get ajouterApres => 'Add after';

  @override
  String get blocSupprime => 'Block deleted.';

  @override
  String get retablir => 'Undo';

  @override
  String get monter => 'Move up';

  @override
  String get descendre => 'Move down';

  @override
  String get dupliquer => 'Duplicate';

  @override
  String get texte => 'Text';

  @override
  String get imageEtTexte => 'Image and text';

  @override
  String get separateur => 'Line';

  @override
  String get espace => 'Space';

  @override
  String get italique => 'Italic';

  @override
  String get adresseLien => 'Link address';

  @override
  String get lienInvalide =>
      'Enter a full address, for example https://inafrica.tech.';

  @override
  String get texteBouton => 'Button text';

  @override
  String get texteBoutonManquant => 'Enter the button text.';

  @override
  String get variableIncorrecte => 'A variable is misspelled.';

  @override
  String get documentAChoisir => 'Choose a document.';

  @override
  String get ouvrirDocument => 'Open the document';

  @override
  String get aGauche => 'Left';

  @override
  String get auCentre => 'Center';

  @override
  String get aDroite => 'Right';

  @override
  String get imageAGauche => 'Image on the left';

  @override
  String get imageADroite => 'Image on the right';

  @override
  String get petit => 'Small';

  @override
  String get moyen => 'Medium';

  @override
  String get grand => 'Large';

  @override
  String get choisirImage => 'Choose an image';

  @override
  String get changerImage => 'Change the image';

  @override
  String get imageRefusee =>
      'This image could not be added. Choose a PNG or JPEG file.';

  @override
  String get fichierTropLourd => 'This file is over 10 MB.';

  @override
  String get passerEnHtml => 'Switch to HTML';

  @override
  String get passerEnHtmlTitre => 'Switch to HTML?';

  @override
  String get passerEnHtmlMessage =>
      'You will no longer be able to edit this message with blocks.';

  @override
  String get documents => 'Documents';

  @override
  String get document => 'Document';

  @override
  String get documentsVideTitre => 'No documents';

  @override
  String get documentsVideMessage =>
      'A confidential document is never e-mailed: its recipients open it with a code.';

  @override
  String get ajouterDocument => 'Add a document';

  @override
  String get modifierDocument => 'Edit the document';

  @override
  String get nomDocument => 'Document name';

  @override
  String get disponibleJusquau => 'Available until';

  @override
  String get retirerDate => 'Remove the date';

  @override
  String get sansLimite => 'No limit';

  @override
  String get fichierAChoisir => 'Choose a file.';

  @override
  String get documentRefuse =>
      'This file is not accepted. Choose a PDF, an image or a recent Office document.';

  @override
  String get envoiFichier => 'Uploading the file';

  @override
  String ajouteLe(String date) {
    return 'Added on $date';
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
      other: '$lecteursString people',
      one: '$lecteursString person',
    );
    return 'Opened by $_temp0 of $totalString';
  }

  @override
  String get expire => 'Expired';

  @override
  String get documentExpire =>
      'This document has expired: its recipients can no longer open it.';

  @override
  String get fichier => 'File';

  @override
  String get taille => 'Size';

  @override
  String get ajoute => 'Added on';

  @override
  String kilooctets(String nombre) {
    return '$nombre KB';
  }

  @override
  String megaoctets(String nombre) {
    return '$nombre MB';
  }

  @override
  String get copierLien => 'Copy the link';

  @override
  String get consultations => 'Views';

  @override
  String get supprimerDocumentTitre => 'Delete this document?';

  @override
  String get supprimerDocumentMessage =>
      'The file will be erased and links already sent will stop working.';

  @override
  String get documentSupprime => 'Document deleted.';

  @override
  String get documentIntrouvable => 'Document not found';

  @override
  String get auditDocumentAjoute => 'Document added';

  @override
  String get auditDocumentModifie => 'Document edited';

  @override
  String get auditDocumentSupprime => 'Document deleted';

  @override
  String get auditDocumentConsulte => 'Document viewed';
}
