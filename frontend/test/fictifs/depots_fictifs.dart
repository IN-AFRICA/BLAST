import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:blast/core/auth/auth_service.dart';
import 'package:blast/core/auth/session.dart';
import 'package:blast/features/administration/domaines.dart';
import 'package:blast/features/administration/journal.dart';
import 'package:blast/features/administration/utilisateurs.dart';
import 'package:blast/features/campagnes/campagnes_repository.dart';
import 'package:blast/features/contacts/contacts_repository.dart';
import 'package:blast/features/documents/documents_repository.dart';
import 'package:blast/features/modeles/modeles_repository.dart';
import 'package:blast/features/segments/segments_repository.dart';
import 'package:blast/features/statistiques/statistiques_repository.dart';

import 'auth_fictif.dart';
import 'campagnes_fictives.dart';
import 'contacts_fictifs.dart';
import 'documents_fictifs.dart';
import 'domaines_fictifs.dart';
import 'journal_fictif.dart';
import 'modeles_fictifs.dart';
import 'segments_fictifs.dart';
import 'statistiques_fictives.dart';
import 'utilisateurs_fictifs.dart';

final _journal = Provider(
  (ref) => JournalFictif(() => ref.read(sessionProvider)?.email ?? ''),
);
final _utilisateurs = Provider(
  (ref) => UtilisateursFictifs(ref.watch(_journal)),
);
final contactsFictifsProvider = Provider(
  (ref) => ContactsFictifs(ref.watch(_journal)),
);
final segmentsFictifsProvider = Provider(
  (ref) =>
      SegmentsFictifs(ref.watch(contactsFictifsProvider), ref.watch(_journal)),
);
final _modeles = Provider((ref) => ModelesFictifs(ref.watch(_journal)));
final _campagnes = Provider(
  (ref) => CampagnesFictives(
    ref.watch(contactsFictifsProvider),
    ref.watch(segmentsFictifsProvider),
    ref.watch(_modeles),
    ref.watch(_journal),
  ),
);

/// Remplace le serveur par des données en mémoire.
final depotsFictifs = [
  authServiceProvider.overrideWith(
    (ref) => AuthServiceFictif(ref.watch(_utilisateurs), ref.watch(_journal)),
  ),
  journalRepositoryProvider.overrideWith((ref) => ref.watch(_journal)),
  utilisateursRepositoryProvider.overrideWith(
    (ref) => ref.watch(_utilisateurs),
  ),
  domainesRepositoryProvider.overrideWith(
    (ref) => DomainesFictifs(ref.watch(_journal)),
  ),
  contactsRepositoryProvider.overrideWith((ref) {
    // Elles donnent l’historique des contacts.
    ref.watch(_campagnes);
    return ref.watch(contactsFictifsProvider);
  }),
  documentsRepositoryProvider.overrideWith(
    (ref) => DocumentsFictifs(ref.watch(_journal)),
  ),
  segmentsRepositoryProvider.overrideWith(
    (ref) => ref.watch(segmentsFictifsProvider),
  ),
  modelesRepositoryProvider.overrideWith((ref) => ref.watch(_modeles)),
  campagnesRepositoryProvider.overrideWith((ref) => ref.watch(_campagnes)),
  statistiquesRepositoryProvider.overrideWith(
    (ref) => StatistiquesFictives(
      ref.watch(_campagnes),
      ref.watch(contactsFictifsProvider),
    ),
  ),
];
