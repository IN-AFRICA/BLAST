import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api.dart';
import 'modele.dart';
import 'modeles_api.dart';

abstract interface class ModelesRepository {
  Future<List<Modele>> lister();

  /// Null si le modèle n’existe pas.
  Future<Modele?> trouver(String id);

  /// Ajoute le modèle si son id est vide, le modifie sinon.
  Future<Modele> enregistrer(Modele modele);

  Future<void> supprimer(String id);
}

final modelesRepositoryProvider = Provider<ModelesRepository>(
  (ref) => ModelesApi(ref.watch(apiProvider)),
);

final modelesProvider = FutureProvider.autoDispose<List<Modele>>(
  (ref) => ref.watch(modelesRepositoryProvider).lister(),
);

final modeleProvider = FutureProvider.autoDispose.family<Modele?, String>(
  (ref, id) => ref.watch(modelesRepositoryProvider).trouver(id),
);
