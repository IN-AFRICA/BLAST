import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../settings/langue.dart';

/// Ce que l’appareil garde pour rouvrir la session au prochain lancement.
abstract interface class Coffre {
  /// Null si aucune session n’est à rouvrir.
  Future<String?> lire();

  Future<void> garder(String renouvellement);

  Future<void> vider();
}

/// Trousseau chiffré du système.
class CoffreNatif implements Coffre {
  const CoffreNatif();

  static const _stockage = FlutterSecureStorage();
  static const _cle = 'renouvellement';

  @override
  Future<String?> lire() async {
    try {
      return await _stockage.read(key: _cle);
    } on Exception {
      // Illisible, par exemple après une restauration sur un autre appareil.
      return null;
    }
  }

  @override
  Future<void> garder(String renouvellement) =>
      _stockage.write(key: _cle, value: renouvellement);

  @override
  Future<void> vider() => _stockage.delete(key: _cle);
}

/// Sur le web, le jeton est dans un cookie que l’application ne peut pas lire.
/// On retient seulement qu’une session est ouverte : si le serveur ne répond pas
/// à la déconnexion, le cookie reste mais ne sert plus.
class CoffreWeb implements Coffre {
  const CoffreWeb(this._preferences);

  final SharedPreferences _preferences;

  static const _cle = 'session_ouverte';

  @override
  Future<String?> lire() async =>
      (_preferences.getBool(_cle) ?? false) ? '' : null;

  @override
  Future<void> garder(String _) => _preferences.setBool(_cle, true);

  @override
  Future<void> vider() => _preferences.remove(_cle);
}

final coffreProvider = Provider<Coffre>(
  (ref) =>
      kIsWeb ? CoffreWeb(ref.watch(preferencesProvider)) : const CoffreNatif(),
);
