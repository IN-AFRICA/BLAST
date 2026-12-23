import '../../core/auth/role.dart';
import '../../l10n/app_localizations.dart';
import 'journal.dart';

extension RoleLibelle on Role {
  String libelle(AppLocalizations l10n) => switch (this) {
    Role.administrateur => l10n.roleAdministrateur,
    Role.gestionnaire => l10n.roleGestionnaire,
    Role.analyste => l10n.roleAnalyste,
  };
}

extension RoleDetail on Role {
  String detail(AppLocalizations l10n) => switch (this) {
    Role.administrateur => l10n.roleAdministrateurDetail,
    Role.gestionnaire => l10n.roleGestionnaireDetail,
    Role.analyste => l10n.roleAnalysteDetail,
  };
}

extension ActionAuditLibelle on ActionAudit {
  String libelle(AppLocalizations l10n) => switch (this) {
    ActionAudit.connexion => l10n.auditConnexion,
    ActionAudit.contactEnregistre => l10n.auditContactEnregistre,
    ActionAudit.contactSupprime => l10n.auditContactSupprime,
    ActionAudit.contactDesabonne => l10n.auditContactDesabonne,
    ActionAudit.confirmationDemandee => l10n.auditConfirmationDemandee,
    ActionAudit.adresseBloquee => l10n.auditAdresseBloquee,
    ActionAudit.contactsImportes => l10n.auditContactsImportes,
    ActionAudit.contactsExportes => l10n.auditContactsExportes,
    ActionAudit.segmentEnregistre => l10n.auditSegmentEnregistre,
    ActionAudit.segmentSupprime => l10n.auditSegmentSupprime,
    ActionAudit.modeleEnregistre => l10n.auditModeleEnregistre,
    ActionAudit.modeleSupprime => l10n.auditModeleSupprime,
    ActionAudit.campagneEnregistree => l10n.auditCampagneEnregistree,
    ActionAudit.campagneSupprimee => l10n.auditCampagneSupprimee,
    ActionAudit.campagneTestee => l10n.auditCampagneTestee,
    ActionAudit.campagneLancee => l10n.auditCampagneLancee,
    ActionAudit.campagneProgrammee => l10n.auditCampagneProgrammee,
    ActionAudit.campagneSuspendue => l10n.auditCampagneSuspendue,
    ActionAudit.campagneReprise => l10n.auditCampagneReprise,
    ActionAudit.campagneAnnulee => l10n.auditCampagneAnnulee,
    ActionAudit.utilisateurInvite => l10n.auditUtilisateurInvite,
    ActionAudit.utilisateurModifie => l10n.auditUtilisateurModifie,
    ActionAudit.documentAjoute => l10n.auditDocumentAjoute,
    ActionAudit.documentModifie => l10n.auditDocumentModifie,
    ActionAudit.documentSupprime => l10n.auditDocumentSupprime,
    ActionAudit.documentConsulte => l10n.auditDocumentConsulte,
    ActionAudit.domaineAjoute => l10n.auditDomaineAjoute,
    ActionAudit.domaineSupprime => l10n.auditDomaineSupprime,
  };
}
