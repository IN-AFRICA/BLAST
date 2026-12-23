import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api.dart';
import 'auth_api.dart';
import 'role.dart';

/// Personne connectée.
class Session {
  const Session({
    required this.email,
    required this.role,
    this.doubleAuth = false,
  });

  final String email;
  final Role role;

  /// Un code est demandé à chaque connexion.
  final bool doubleAuth;

  bool peut(Droit droit) => role.peut(droit);
}

/// Réponse à une adresse et un mot de passe corrects.
sealed class ReponseConnexion {
  const ReponseConnexion();
}

class ConnexionReussie extends ReponseConnexion {
  const ConnexionReussie(this.session);

  final Session session;
}

/// Il manque le code de l’application d’authentification.
class CodeDemande extends ReponseConnexion {
  const CodeDemande(this.jeton);

  /// À renvoyer avec le code.
  final String jeton;
}

/// Adresse ou mot de passe refusé. Ne dit pas lequel des deux, pour ne pas
/// révéler quels comptes existent.
class IdentifiantsInvalides implements Exception {
  const IdentifiantsInvalides();
}

class CodeInvalide implements Exception {
  const CodeInvalide();
}

/// Trop d’échecs de suite : le compte est bloqué un moment.
class TropDEssais implements Exception {
  const TropDEssais();
}

/// Le code a été demandé il y a trop longtemps : il faut redonner le mot de
/// passe.
class DemandeExpiree implements Exception {
  const DemandeExpiree();
}

abstract interface class AuthService {
  /// Session gardée par l’appareil ; null s’il faut se connecter.
  Future<Session?> restaurer();

  /// Lève [IdentifiantsInvalides] ou [TropDEssais].
  Future<ReponseConnexion> connecter({
    required String email,
    required String motDePasse,
  });

  /// Lève [CodeInvalide], [DemandeExpiree] ou [TropDEssais].
  Future<Session> verifierCode({required String jeton, required String code});

  /// Clé à saisir dans l’application d’authentification.
  Future<String> preparerDoubleAuth();

  /// Confirme que l’application est bien réglée. Lève [CodeInvalide].
  Future<void> activerDoubleAuth(String code);

  Future<void> desactiverDoubleAuth();

  Future<void> deconnecter();
}

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthApi(ref.watch(apiProvider)),
);
