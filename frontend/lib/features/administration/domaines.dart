import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api.dart';
import 'domaines_api.dart';

/// Enregistrement DNS à créer chez l’hébergeur du domaine.
typedef EnregistrementDns = ({
  /// SPF, DKIM ou DMARC.
  String role,
  String nom,
  String valeur,
  bool verifie,
});

@immutable
class Domaine {
  const Domaine({required this.id, required this.nom, required this.dns});

  final String id;
  final String nom;

  /// Tous de type TXT.
  final List<EnregistrementDns> dns;

  /// Blast n’envoie que depuis un domaine vérifié.
  bool get verifie => dns.every((e) => e.verifie);
}

class DomaineExistant implements Exception {
  const DomaineExistant();
}

abstract interface class DomainesRepository {
  Future<List<Domaine>> lister();

  /// Lève [DomaineExistant].
  Future<void> ajouter(String nom);

  /// Relit les enregistrements DNS.
  Future<void> verifier(String id);

  Future<void> supprimer(String id);
}

final domainesRepositoryProvider = Provider<DomainesRepository>(
  (ref) => DomainesApi(ref.watch(apiProvider)),
);

final domainesProvider = FutureProvider.autoDispose<List<Domaine>>(
  (ref) => ref.watch(domainesRepositoryProvider).lister(),
);
