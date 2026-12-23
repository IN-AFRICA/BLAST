import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api.dart';
import '../../core/fichiers.dart';
import 'blocs/bloc_message.dart';
import 'modele.dart';
import 'modeles_api.dart';

abstract interface class ModelesRepository {
  Future<List<Modele>> lister();

  /// Null si le modèle n’existe pas.
  Future<Modele?> trouver(String id);

  /// Ajoute le modèle si son id est vide, le modifie sinon.
  Future<Modele> enregistrer(Modele modele);

  Future<void> supprimer(String id);

  /// Messages prêts à adapter.
  Future<List<Depart>> bibliotheque();

  /// HTML de ces blocs, même incomplets.
  Future<String> rendre(List<BlocMessage> blocs);

  /// Rend l’adresse publique de l’image.
  Future<String> ajouterImage(FichierChoisi fichier);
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

final bibliothequeProvider = FutureProvider.autoDispose<List<Depart>>(
  (ref) => ref.watch(modelesRepositoryProvider).bibliotheque(),
);

/// HTML de blocs écrits en JSON, comme les donne [ecrireBlocs].
final renduProvider = FutureProvider.autoDispose.family<String, String>(
  (ref, blocs) => ref
      .watch(modelesRepositoryProvider)
      .rendre(lireBlocs(jsonDecode(blocs) as List)),
);

/// Départs d’un nouveau modèle, en plus des clés de la bibliothèque.
abstract final class DepartModele {
  static const vide = 'vide';
  static const html = 'html';
  static const _copie = 'copie-';
  static String copie(String id) => '$_copie$id';
}

/// Modèle à compléter ; null si ce départ n’existe pas.
final departProvider = FutureProvider.autoDispose.family<Modele?, String>((
  ref,
  depart,
) async {
  if (depart == DepartModele.html) {
    return const Modele(id: '', nom: '', objet: '');
  }
  if (depart == DepartModele.vide) {
    return Modele(
      id: '',
      nom: '',
      objet: '',
      blocs: [BlocMessage(TypeBloc.titre), BlocMessage(TypeBloc.texte)],
    );
  }
  final depot = ref.watch(modelesRepositoryProvider);
  if (depart.startsWith(DepartModele._copie)) {
    final id = depart.substring(DepartModele._copie.length);
    final modele = await depot.trouver(id);
    return modele == null
        ? null
        : Modele(
            id: '',
            nom: modele.nom,
            objet: modele.objet,
            html: modele.html,
            blocs: modele.blocs,
          );
  }
  final departs = await ref.watch(bibliothequeProvider.future);
  final choisi = departs.where((d) => d.cle == depart).firstOrNull;
  return choisi == null
      ? null
      : Modele(
          id: '',
          nom: choisi.nom,
          objet: choisi.objet,
          blocs: choisi.blocs,
        );
});
