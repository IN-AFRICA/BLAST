import 'package:flutter/foundation.dart';

const _choisie = String.fromEnvironment('API_URL');

/// Adresse du serveur Django, sans barre finale. Se choisit au lancement avec
/// `--dart-define=API_URL=…`.
///
/// Sur le web, toujours « localhost » et jamais 127.0.0.1 : le navigateur n’y
/// verrait pas le même site et n’enverrait pas le cookie de session.
String adresseApi() {
  if (_choisie.isNotEmpty) {
    if (kReleaseMode && !_protegee(Uri.parse(_choisie))) {
      throw StateError('Une version publiée parle au serveur en https.');
    }
    return _choisie;
  }
  if (!kReleaseMode) {
    // L’émulateur Android voit l’ordinateur sous cette adresse.
    final emulateur =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return emulateur ? 'http://10.0.2.2:8000' : 'http://localhost:8000';
  }
  // En ligne, l’application web et l’API ont la même adresse.
  if (kIsWeb) return Uri.base.origin;
  throw StateError('Compilez avec --dart-define=API_URL=https://…');
}

/// « localhost » reste permis pour un essai sur un téléphone branché.
bool _protegee(Uri adresse) =>
    adresse.isScheme('https') || adresse.host == 'localhost';
