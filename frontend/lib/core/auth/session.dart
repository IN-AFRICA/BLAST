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

  Future<void> connecter({
    required String email,
    required String motDePasse,
  }) async {
    state = await ref
        .read(authServiceProvider)
        .connecter(email: email, motDePasse: motDePasse);
  }

  Future<void> deconnecter() async {
    // L’écran se ferme même si le serveur ne répond pas.
    try {
      await ref.read(authServiceProvider).deconnecter();
    } finally {
      state = null;
    }
  }
}
