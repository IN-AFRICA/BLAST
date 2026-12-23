import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api.dart';
import '../../core/fichiers.dart';
import 'document.dart';
import 'documents_api.dart';

/// Le type ou le contenu du fichier n’est pas accepté.
class FichierNonAccepte implements Exception {
  const FichierNonAccepte();
}

abstract interface class DocumentsRepository {
  static const parPage = 25;

  Future<List<Document>> lister();

  /// Null si le document n’existe pas.
  Future<Document?> trouver(String id);

  /// Lève [FichierNonAccepte] ou [FichierTropGros].
  Future<Document> ajouter(
    FichierChoisi fichier, {
    required String nom,
    DateTime? expireLe,
  });

  Future<Document> modifier(
    String id, {
    required String nom,
    DateTime? expireLe,
  });

  /// Efface aussi le fichier : les liens déjà envoyés ne s’ouvrent plus.
  Future<void> supprimer(String id);

  Future<PageConsultations> consultations(String id, int page);
}

final documentsRepositoryProvider = Provider<DocumentsRepository>(
  (ref) => DocumentsApi(ref.watch(apiProvider)),
);

final documentsProvider = FutureProvider.autoDispose<List<Document>>(
  (ref) => ref.watch(documentsRepositoryProvider).lister(),
);

final documentProvider = FutureProvider.autoDispose.family<Document?, String>(
  (ref, id) => ref.watch(documentsRepositoryProvider).trouver(id),
);

final consultationsProvider = FutureProvider.autoDispose
    .family<PageConsultations, ({String id, int page})>(
      (ref, demande) => ref
          .watch(documentsRepositoryProvider)
          .consultations(demande.id, demande.page),
    );
