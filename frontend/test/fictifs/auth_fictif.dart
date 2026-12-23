import 'package:blast/core/auth/auth_service.dart';
import 'package:blast/core/auth/role.dart';
import 'package:blast/features/administration/journal.dart';

import 'journal_fictif.dart';
import 'utilisateurs_fictifs.dart';

/// Accepte toute adresse avec un mot de passe d’au moins 8 caractères. Le code
/// est toujours 123456.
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
  Future<Session?> restaurer() async => null;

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
