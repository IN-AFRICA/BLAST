import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_service.dart';

/// Session en cours ; null si personne n’est connecté. Gardée en mémoire
/// seulement : recharger l’application demande de se reconnecter.
final sessionProvider = NotifierProvider<SessionController, Session?>(
  SessionController.new,
);

class SessionController extends Notifier<Session?> {
  @override
  Session? build() => null;

  AuthService get _service => ref.read(authServiceProvider);

  /// Rend une demande de code si le compte a la double authentification, et
  /// null si la session est ouverte.
  Future<CodeDemande?> connecter({
    required String email,
    required String motDePasse,
  }) async {
    switch (await _service.connecter(email: email, motDePasse: motDePasse)) {
      case ConnexionReussie(:final session):
        state = session;
        return null;
      case final CodeDemande demande:
        return demande;
    }
  }

  Future<void> verifierCode(CodeDemande demande, String code) async {
    state = await _service.verifierCode(jeton: demande.jeton, code: code);
  }

  Future<void> activerDoubleAuth(String code) async {
    await _service.activerDoubleAuth(code);
    _doubleAuth(true);
  }

  Future<void> desactiverDoubleAuth() async {
    await _service.desactiverDoubleAuth();
    _doubleAuth(false);
  }

  void _doubleAuth(bool active) {
    if (state case final Session session) {
      state = Session(
        email: session.email,
        role: session.role,
        doubleAuth: active,
      );
    }
  }

  Future<void> deconnecter() async {
    // L’écran se ferme même si le serveur ne répond pas.
    try {
      await _service.deconnecter();
    } finally {
      state = null;
    }
  }
}
