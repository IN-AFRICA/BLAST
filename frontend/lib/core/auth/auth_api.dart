import '../api/api.dart';
import 'auth_service.dart';
import 'role.dart';

class AuthApi implements AuthService {
  const AuthApi(this._api);

  final Api _api;

  static const _refus = {
    'identifiantsInvalides': IdentifiantsInvalides(),
    'codeInvalide': CodeInvalide(),
    'jetonExpire': DemandeExpiree(),
    'tropDEssais': TropDEssais(),
    'throttled': TropDEssais(),
  };

  static Session _session(Json reponse) {
    final utilisateur = reponse['utilisateur'] as Json;
    return Session(
      email: utilisateur['email'] as String,
      role: Role.values.byName(utilisateur['role'] as String),
      doubleAuth: utilisateur['double_auth'] as bool,
    );
  }

  @override
  Future<Session?> restaurer() async {
    try {
      final reponse = await _api.rouvrir();
      return reponse == null ? null : _session(reponse);
    } on ApiException {
      return null;
    }
  }

  @override
  Future<ReponseConnexion> connecter({
    required String email,
    required String motDePasse,
  }) async {
    final reponse = await _api
        .identifier('login', {'email': email, 'mot_de_passe': motDePasse})
        .siRefus(_refus);
    return switch (reponse) {
      {'jeton': final String jeton} => CodeDemande(jeton),
      _ => ConnexionReussie(_session(reponse)),
    };
  }

  @override
  Future<Session> verifierCode({
    required String jeton,
    required String code,
  }) async => _session(
    await _api
        .identifier('code', {'jeton': jeton, 'code': code})
        .siRefus(_refus),
  );

  @override
  Future<String> preparerDoubleAuth() async =>
      (await _api.post('auth/2fa') as Json)['cle'] as String;

  @override
  Future<void> activerDoubleAuth(String code) =>
      _api.put('auth/2fa', {'code': code}).siRefus(_refus);

  @override
  Future<void> desactiverDoubleAuth() => _api.delete('auth/2fa');

  @override
  Future<void> deconnecter() async {
    try {
      await _api.post('auth/logout').timeout(const Duration(seconds: 4));
    } finally {
      await _api.oublier();
    }
  }
}
