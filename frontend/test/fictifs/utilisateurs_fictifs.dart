import 'package:blast/core/auth/role.dart';
import 'package:blast/features/administration/journal.dart';
import 'package:blast/features/administration/utilisateurs.dart';

import 'journal_fictif.dart';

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
  Future<void> envoyerLien(String id) => Future<void>.delayed(_delai);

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
