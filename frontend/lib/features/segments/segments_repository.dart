import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../administration/journal.dart';
import '../contacts/contacts_repository.dart';
import 'segment.dart';
import 'segments_fictifs.dart';

abstract interface class SegmentsRepository {
  Future<List<Segment>> lister();

  /// Null si le segment n’existe pas.
  Future<Segment?> trouver(String id);

  /// Ajoute le segment si son id est vide, le modifie sinon.
  Future<Segment> enregistrer(Segment segment);

  Future<void> supprimer(String id);

  /// Compte les contacts d’un segment sans l’enregistrer.
  Future<Audience> compter(Groupe regles);
}

/// PROVISOIRE : données fictives, à remplacer par l’API Django.
final segmentsFictifsProvider = Provider(
  (ref) => SegmentsFictifs(
    ref.watch(contactsFictifsProvider),
    ref.watch(journalFictifProvider),
  ),
);

final segmentsRepositoryProvider = Provider<SegmentsRepository>(
  (ref) => ref.watch(segmentsFictifsProvider),
);

final segmentsProvider = FutureProvider.autoDispose<List<Segment>>((ref) {
  ref.watch(revisionContactsProvider);
  return ref.watch(segmentsRepositoryProvider).lister();
});

final segmentProvider = FutureProvider.autoDispose.family<Segment?, String>(
  (ref, id) => ref.watch(segmentsRepositoryProvider).trouver(id),
);
