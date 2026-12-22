import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Personne connectée.
class Session {
  const Session({required this.email});

  final String email;
}

/// Adresse ou mot de passe refusé. Ne dit pas lequel des deux, pour ne pas
/// révéler quels comptes existent.
class IdentifiantsInvalides implements Exception {
  const IdentifiantsInvalides();
}

/// Connexion à Blast. L’interface reste la même quand l’API Django remplacera
/// la version fictive.
abstract interface class AuthService {
  /// Lève [IdentifiantsInvalides] si l’adresse ou le mot de passe est refusé.
  Future<Session> connecter({
    required String email,
    required String motDePasse,
  });

  Future<void> deconnecter();
}

/// PROVISOIRE, ne protège rien : accepte toute adresse avec un mot de passe
/// d’au moins 8 caractères. À remplacer par l’API avant toute mise en ligne.
class AuthServiceFictif implements AuthService {
  const AuthServiceFictif();

  @override
  Future<Session> connecter({
    required String email,
    required String motDePasse,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (motDePasse.length < 8) throw const IdentifiantsInvalides();
    return Session(email: email);
  }

  @override
  Future<void> deconnecter() async {}
}

final authServiceProvider = Provider<AuthService>(
  (ref) => const AuthServiceFictif(),
);
