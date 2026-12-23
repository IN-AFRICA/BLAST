import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api.dart';
import '../../core/auth/role.dart';
import 'utilisateurs_api.dart';

@immutable
class Utilisateur {
  const Utilisateur({
    required this.id,
    required this.email,
    required this.nom,
    required this.role,
    this.actif = true,
    this.doubleAuth = false,
  });

  final String id;
  final String email;
  final String nom;
  final Role role;

  /// Un compte désactivé ne peut plus se connecter ; son historique reste.
  final bool actif;
  final bool doubleAuth;
}

/// Un compte a déjà cette adresse.
class CompteExistant implements Exception {
  const CompteExistant();
}

/// Il doit toujours rester un administrateur actif.
class DernierAdministrateur implements Exception {
  const DernierAdministrateur();
}

abstract interface class UtilisateursRepository {
  Future<List<Utilisateur>> lister();

  /// Envoie une invitation : la personne choisit elle-même son mot de passe.
  /// Lève [CompteExistant].
  Future<void> inviter({
    required String email,
    required String nom,
    required Role role,
  });

  /// Lève [DernierAdministrateur].
  Future<void> modifier(String id, {required Role role, required bool actif});

  /// Envoie un nouveau lien pour choisir son mot de passe.
  Future<void> envoyerLien(String id);
}

final utilisateursRepositoryProvider = Provider<UtilisateursRepository>(
  (ref) => UtilisateursApi(ref.watch(apiProvider)),
);

final utilisateursProvider = FutureProvider.autoDispose<List<Utilisateur>>(
  (ref) => ref.watch(utilisateursRepositoryProvider).lister(),
);
