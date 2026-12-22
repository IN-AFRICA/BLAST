import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'modele.dart';
import 'modeles_fictifs.dart';

abstract interface class ModelesRepository {
  Future<List<Modele>> lister();

  /// Null si le modèle n’existe pas.
  Future<Modele?> trouver(String id);

  /// Ajoute le modèle si son id est vide, le modifie sinon.
  Future<Modele> enregistrer(Modele modele);

  Future<void> supprimer(String id);
}

/// PROVISOIRE : données fictives, à remplacer par l’API Django.
final modelesRepositoryProvider = Provider<ModelesRepository>(
  (ref) => ModelesFictifs(),
);

final modelesProvider = FutureProvider.autoDispose<List<Modele>>(
  (ref) => ref.watch(modelesRepositoryProvider).lister(),
);

final modeleProvider = FutureProvider.autoDispose.family<Modele?, String>(
  (ref, id) => ref.watch(modelesRepositoryProvider).trouver(id),
);
