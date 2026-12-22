import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/role.dart';
import 'journal.dart';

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
}

/// PROVISOIRE : comptes fictifs, à remplacer par l’API Django.
class UtilisateursFictifs implements UtilisateursRepository {
  UtilisateursFictifs(this._journal);

  final JournalFictif _journal;

  static const _delai = Duration(milliseconds: 300);

  final List<Utilisateur> _utilisateurs = [
    const Utilisateur(
      id: '1',
      email: 'admin@blast.example',
      nom: 'Compte administrateur',
      role: Role.administrateur,
      doubleAuth: true,
    ),
    const Utilisateur(
      id: '2',
      email: 'gestion@blast.example',
      nom: 'Compte gestionnaire',
      role: Role.gestionnaire,
    ),
    const Utilisateur(
      id: '3',
      email: 'analyse@blast.example',
      nom: 'Compte analyste',
      role: Role.analyste,
    ),
  ];

  Utilisateur? parEmail(String email) =>
      _utilisateurs.where((u) => u.email == email).firstOrNull;

  @override
  Future<List<Utilisateur>> lister() async {
    await Future<void>.delayed(_delai);
    return List.unmodifiable(_utilisateurs);
  }

  @override
  Future<void> inviter({
    required String email,
    required String nom,
    required Role role,
  }) async {
    await Future<void>.delayed(_delai);
    if (parEmail(email) != null) throw const CompteExistant();
    _utilisateurs.add(
      Utilisateur(
        id: '${_utilisateurs.length + 1}',
        email: email,
        nom: nom,
        role: role,
      ),
    );
    _journal.noter(ActionAudit.utilisateurInvite, email);
  }

  @override
  Future<void> modifier(
    String id, {
    required Role role,
    required bool actif,
  }) async {
    await Future<void>.delayed(_delai);
    final index = _utilisateurs.indexWhere((u) => u.id == id);
    final ancien = _utilisateurs[index];
    final resteUnAdmin = _utilisateurs.any(
      (u) => u.id != id && u.actif && u.role == Role.administrateur,
    );
    if (!resteUnAdmin && (role != Role.administrateur || !actif)) {
      throw const DernierAdministrateur();
    }
    _utilisateurs[index] = Utilisateur(
      id: id,
      email: ancien.email,
      nom: ancien.nom,
      role: role,
      actif: actif,
      doubleAuth: ancien.doubleAuth,
    );
    _journal.noter(ActionAudit.utilisateurModifie, ancien.email);
  }
}

final utilisateursFictifsProvider = Provider(
  (ref) => UtilisateursFictifs(ref.watch(journalFictifProvider)),
);

final utilisateursRepositoryProvider = Provider<UtilisateursRepository>(
  (ref) => ref.watch(utilisateursFictifsProvider),
);

final utilisateursProvider = FutureProvider.autoDispose<List<Utilisateur>>(
  (ref) => ref.watch(utilisateursRepositoryProvider).lister(),
);
