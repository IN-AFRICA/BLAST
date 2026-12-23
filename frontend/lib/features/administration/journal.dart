import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api.dart';
import 'journal_api.dart';

/// Actions gardées dans le journal d’audit.
enum ActionAudit {
  connexion,
  contactEnregistre,
  contactSupprime,
  contactDesabonne,
  confirmationDemandee,
  adresseBloquee,
  contactsImportes,
  contactsExportes,
  segmentEnregistre,
  segmentSupprime,
  modeleEnregistre,
  modeleSupprime,
  campagneEnregistree,
  campagneSupprimee,
  campagneTestee,
  campagneLancee,
  campagneProgrammee,
  campagneSuspendue,
  campagneReprise,
  campagneAnnulee,
  utilisateurInvite,
  utilisateurModifie,
  documentAjoute,
  documentModifie,
  documentSupprime,
  documentConsulte,
  domaineAjoute,
  domaineSupprime,
}

typedef EntreeAudit = ({
  DateTime date,
  String auteur,
  ActionAudit action,

  /// Ce que l’action a touché ; vide pour une connexion.
  String objet,
});

typedef PageAudit = ({List<EntreeAudit> entrees, int total});

/// Le journal se lit, mais ne se modifie jamais depuis l’application.
abstract interface class JournalRepository {
  static const parPage = 25;

  Future<PageAudit> lire({ActionAudit? action, int page = 0});
}

final journalRepositoryProvider = Provider<JournalRepository>(
  (ref) => JournalApi(ref.watch(apiProvider)),
);

final journalProvider = FutureProvider.autoDispose
    .family<PageAudit, ({ActionAudit? action, int page})>(
      (ref, demande) => ref
          .watch(journalRepositoryProvider)
          .lire(action: demande.action, page: demande.page),
    );
