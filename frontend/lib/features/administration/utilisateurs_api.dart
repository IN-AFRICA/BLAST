import '../../core/api/api.dart';
import '../../core/auth/role.dart';
import 'utilisateurs.dart';

class UtilisateursApi implements UtilisateursRepository {
  const UtilisateursApi(this._api);

  final Api _api;

  @override
  Future<List<Utilisateur>> lister() async => [
    for (final Json u in await _api.get('users'))
      Utilisateur(
        id: u['id'] as String,
        email: u['email'] as String,
        nom: u['nom'] as String,
        role: Role.values.byName(u['role'] as String),
        actif: u['actif'] as bool,
        doubleAuth: u['double_auth'] as bool,
      ),
  ];

  @override
  Future<void> inviter({
    required String email,
    required String nom,
    required Role role,
  }) => _api
      .post('users', {'email': email, 'nom': nom, 'role': role.name})
      .siRefus(const {'compteExistant': CompteExistant()});

  @override
  Future<void> modifier(String id, {required Role role, required bool actif}) =>
      _api.patch('users/$id', {'role': role.name, 'actif': actif}).siRefus(
        const {'dernierAdministrateur': DernierAdministrateur()},
      );

  @override
  Future<void> envoyerLien(String id) => _api.post('users/$id/reset');
}
