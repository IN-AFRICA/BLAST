import 'package:flutter/material.dart';

import '../../core/api/api.dart';
import '../../core/dates.dart';
import '../../core/ui/etiquette.dart';
import '../../l10n/app_localizations.dart';
import 'campagne.dart';

extension EtatCampagneLibelle on EtatCampagne {
  String libelle(AppLocalizations l10n) => switch (this) {
    EtatCampagne.brouillon => l10n.etatBrouillon,
    EtatCampagne.programmee => l10n.etatProgrammee,
    EtatCampagne.enCours => l10n.etatEnCours,
    EtatCampagne.enPause => l10n.etatEnPause,
    EtatCampagne.terminee => l10n.etatTerminee,
    EtatCampagne.annulee => l10n.etatAnnulee,
  };

  TonEtiquette get ton => switch (this) {
    EtatCampagne.programmee || EtatCampagne.enCours => TonEtiquette.actif,
    EtatCampagne.enPause => TonEtiquette.alerte,
    EtatCampagne.terminee => TonEtiquette.succes,
    // Le ton neutre se confondrait avec le fond des cartes.
    EtatCampagne.brouillon || EtatCampagne.annulee => TonEtiquette.discret,
  };
}

extension EtatEnvoiLibelle on EtatEnvoi {
  String libelle(AppLocalizations l10n) => switch (this) {
    EtatEnvoi.enAttente => l10n.envoiEnAttente,
    EtatEnvoi.envoye => l10n.envoiEnvoye,
    EtatEnvoi.echec => l10n.envoiEchec,
    EtatEnvoi.rebond => l10n.envoiRebond,
    EtatEnvoi.ignore => l10n.envoiIgnore,
    EtatEnvoi.annule => l10n.envoiAnnule,
  };

  TonEtiquette get ton => switch (this) {
    EtatEnvoi.enAttente => TonEtiquette.neutre,
    EtatEnvoi.envoye => TonEtiquette.succes,
    EtatEnvoi.echec || EtatEnvoi.rebond => TonEtiquette.alerte,
    EtatEnvoi.ignore || EtatEnvoi.annule => TonEtiquette.discret,
  };
}

/// Pourquoi le serveur a refusé une action sur une campagne.
String refusDe(Exception erreur, AppLocalizations l10n) => switch (erreur) {
  ApiException(code: 'domaineNonVerifie') => l10n.domaineNonVerifie,
  ApiException(code: 'envoiImpossible') => l10n.envoiImpossible,
  ApiException(code: 'etatInvalide') => l10n.campagneDepassee,
  ApiException(code: 'aucunContact') => l10n.lancementSansContact,
  ApiException(code: 'dateFuture') => l10n.dateFuture,
  _ => l10n.operationImpossible,
};

/// Destinataires choisis : « Tous les contacts » ou le nom du segment.
String cibleDe(Campagne campagne, AppLocalizations l10n) =>
    campagne.segmentId == null
    ? l10n.tousLesContacts
    : campagne.segmentNom ?? l10n.segmentSupprimeChoisi;

/// Une ligne qui dit où en est la campagne.
String avancementDe(Campagne campagne, BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final bilan = campagne.bilan;
  return switch (campagne.etat) {
    EtatCampagne.brouillon => switch (campagne.audience) {
      null => '',
      final a => l10n.audience(a.joignables, a.total),
    },
    EtatCampagne.programmee => l10n.departLe(
      dateEtHeure(context, campagne.programmeePour!),
    ),
    EtatCampagne.enCours ||
    EtatCampagne.enPause => l10n.traitesSur(bilan.traites, bilan.destinataires),
    EtatCampagne.terminee || EtatCampagne.annulee => l10n.envoyesLe(
      bilan.envoyes,
      dateEtHeure(context, campagne.lanceeLe!),
    ),
  };
}
