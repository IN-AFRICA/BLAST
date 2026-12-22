import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/administration/journal.dart';
import '../../features/administration/utilisateurs.dart';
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

/// Connexion à Blast. L’interface reste la même quand l’API Django remplacera
/// la version fictive.
abstract interface class AuthService {
  /// Lève [IdentifiantsInvalides] ou [TropDEssais].
  Future<ReponseConnexion> connecter({
    required String email,
    required String motDePasse,
  });

  /// Lève [CodeInvalide] ou [TropDEssais].
  Future<Session> verifierCode({required String jeton, required String code});

  /// Clé à saisir dans l’application d’authentification.
  Future<String> preparerDoubleAuth();

  /// Confirme que l’application est bien réglée. Lève [CodeInvalide].
  Future<void> activerDoubleAuth(String code);

  Future<void> desactiverDoubleAuth();

  Future<void> deconnecter();
}

/// PROVISOIRE, ne protège rien : accepte toute adresse avec un mot de passe
/// d’au moins 8 caractères. À remplacer par l’API avant toute mise en ligne.
///
/// Les utilisateurs de l’administration gardent leur rôle, les autres adresses
/// sont administrateurs. Le code est toujours 123456.
class AuthServiceFictif implements AuthService {
  AuthServiceFictif(this._utilisateurs, this._journal);

  final UtilisateursFictifs _utilisateurs;
  final JournalFictif _journal;

  static const _delai = Duration(milliseconds: 600);
  static const _essaisMax = 5;
  static const _code = '123456';

  final Map<String, int> _echecs = {};

  void _controlerEssais(String email) {
    if ((_echecs[email] ?? 0) >= _essaisMax) throw const TropDEssais();
  }

  void _noterEchec(String email) =>
      _echecs.update(email, (n) => n + 1, ifAbsent: () => 1);

  Session _ouvrir(String email) {
    _echecs.remove(email);
    _journal.noter(ActionAudit.connexion, '', auteur: email);
    final connu = _utilisateurs.parEmail(email);
    return Session(
      email: email,
      role: connu?.role ?? Role.administrateur,
      doubleAuth: connu?.doubleAuth ?? false,
    );
  }

  @override
  Future<ReponseConnexion> connecter({
    required String email,
    required String motDePasse,
  }) async {
    await Future<void>.delayed(_delai);
    final adresse = email.toLowerCase();
    _controlerEssais(adresse);
    final connu = _utilisateurs.parEmail(adresse);
    if (motDePasse.length < 8 || connu?.actif == false) {
      _noterEchec(adresse);
      throw const IdentifiantsInvalides();
    }
    if (connu?.doubleAuth ?? false) return CodeDemande(adresse);
    return ConnexionReussie(_ouvrir(adresse));
  }

  @override
  Future<Session> verifierCode({
    required String jeton,
    required String code,
  }) async {
    await Future<void>.delayed(_delai);
    _controlerEssais(jeton);
    if (code != _code) {
      _noterEchec(jeton);
      throw const CodeInvalide();
    }
    return _ouvrir(jeton);
  }

  @override
  Future<String> preparerDoubleAuth() async {
    await Future<void>.delayed(_delai);
    return 'JBSW Y3DP EHPK 3PXP';
  }

  @override
  Future<void> activerDoubleAuth(String code) async {
    await Future<void>.delayed(_delai);
    if (code != _code) throw const CodeInvalide();
  }

  @override
  Future<void> desactiverDoubleAuth() => Future<void>.delayed(_delai);

  @override
  Future<void> deconnecter() async {}
}

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthServiceFictif(
    ref.watch(utilisateursFictifsProvider),
    ref.watch(journalFictifProvider),
  ),
);
