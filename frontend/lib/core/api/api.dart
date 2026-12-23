import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../fichiers.dart';
import 'adresse_api.dart';
import 'coffre.dart';

typedef Json = Map<String, dynamic>;

/// Le serveur a refusé une demande, ou n’a pas répondu.
class ApiException implements Exception {
  const ApiException(this.code, [this.statut]);

  /// Le serveur n’a pas répondu.
  static const injoignable = 'injoignable';

  /// Raison donnée par le serveur, comme « compteExistant ».
  final String code;
  final int? statut;

  @override
  String toString() => 'ApiException($code, $statut)';
}

/// Échanges avec l’API Django.
///
/// Le jeton d’accès, valable quelques minutes, reste en mémoire. Il est
/// renouvelé tout seul quand il expire.
class Api {
  Api(this._coffre, {required this.siSessionPerdue, Dio? dio})
    : _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = '${adresseApi()}/api/v1/'
      ..connectTimeout = const Duration(seconds: 10)
      ..receiveTimeout = const Duration(seconds: 30)
      ..headers['X-Blast-Client'] = kIsWeb ? 'web' : 'natif'
      ..extra['withCredentials'] = true;
  }

  final Dio _dio;
  final Coffre _coffre;

  /// La session ne peut plus être renouvelée.
  final VoidCallback siSessionPerdue;

  String? _acces;
  Future<Json>? _renouvellement;

  /// Augmente quand les jetons sont oubliés : une réponse arrivée après la
  /// déconnexion ne rouvre pas la session.
  int _epoque = 0;

  Future<dynamic> get(String chemin, [Json filtres = const {}]) =>
      _appeler('GET', chemin, filtres: filtres);

  Future<dynamic> post(String chemin, [Object? corps, Duration? delai]) =>
      _appeler('POST', chemin, corps: corps, delai: delai);

  Future<dynamic> put(String chemin, Object? corps) =>
      _appeler('PUT', chemin, corps: corps);

  Future<dynamic> patch(String chemin, Object? corps) =>
      _appeler('PATCH', chemin, corps: corps);

  Future<void> delete(String chemin) => _appeler('DELETE', chemin);

  Future<Uint8List> telecharger(String chemin, Json filtres) async =>
      await _appeler(
        'GET',
        chemin,
        filtres: filtres,
        delai: const Duration(minutes: 2),
        octets: true,
      ) as Uint8List;

  Future<Json> televerser(
    String chemin,
    FichierChoisi fichier, [
    Json champs = const {},
  ]) async => await _appeler(
    'POST',
    chemin,
    corps: FormData.fromMap({
      for (final MapEntry(:key, :value) in champs.entries) key: ?value,
      'fichier': MultipartFile.fromBytes(fichier.octets, filename: fichier.nom),
    }),
    delai: const Duration(minutes: 2),
  ) as Json;

  /// Null si l’élément n’existe pas.
  Future<Json?> trouver(String ressource, String id) async {
    // L’id vient de l’adresse de la page : il peut être n’importe quoi.
    if (int.tryParse(id) == null) return null;
    try {
      return await get('$ressource/$id') as Json;
    } on ApiException catch (erreur) {
      if (erreur.statut == 404) return null;
      rethrow;
    }
  }

  /// Envoie des identifiants. Garde les jetons si la réponse en contient.
  Future<Json> identifier(String chemin, Json corps) async {
    final epoque = _epoque;
    final reponse =
        await _envoyer('POST', 'auth/$chemin', corps: corps) as Json;
    if (epoque != _epoque) throw const ApiException('sessionFermee');
    if (reponse['acces'] case final String acces) {
      _acces = acces;
      await _coffre.garder(reponse['renouvellement'] as String? ?? '');
    }
    return reponse;
  }

  /// Rouvre la session gardée par l’appareil ; null s’il n’y en a pas.
  Future<Json?> rouvrir() async =>
      await _coffre.lire() == null ? null : await _renouveler();

  Future<void> oublier() async {
    _epoque++;
    _acces = null;
    await _coffre.vider();
  }

  /// Un seul renouvellement à la fois : un jeton ne sert qu’une fois.
  Future<Json> _renouveler() => _renouvellement ??= _demanderRenouvellement()
      .whenComplete(() => _renouvellement = null);

  Future<Json> _demanderRenouvellement() async {
    Future<Json> demander() async => identifier('refresh', {
      if (!kIsWeb) 'renouvellement': await _coffre.lire() ?? '',
    });
    try {
      try {
        return await demander();
      } on ApiException catch (erreur) {
        if (!kIsWeb || erreur.statut != 401) rethrow;
        // Un autre onglet vient peut-être de renouveler le même cookie.
        await Future<void>.delayed(const Duration(milliseconds: 500));
        return await demander();
      }
    } on ApiException catch (erreur) {
      if (erreur.statut == 401) await oublier();
      rethrow;
    }
  }

  Future<dynamic> _appeler(
    String methode,
    String chemin, {
    Json filtres = const {},
    Object? corps,
    Duration? delai,
    bool octets = false,
  }) async {
    Future<dynamic> envoyer() => _envoyer(
      methode,
      chemin,
      filtres: filtres,
      // Un formulaire ne s’envoie qu’une fois.
      corps: corps is FormData ? corps.clone() : corps,
      delai: delai,
      octets: octets,
    );
    final acces = _acces;
    try {
      return await envoyer();
    } on ApiException catch (erreur) {
      if (erreur.statut != 401 || acces == null) rethrow;
    }
    // Sauf si un autre appel l’a déjà renouvelé entre-temps.
    if (acces == _acces) {
      try {
        await _renouveler();
      } on ApiException catch (erreur) {
        if (erreur.statut == 401) siSessionPerdue();
        rethrow;
      }
    }
    return envoyer();
  }

  Future<dynamic> _envoyer(
    String methode,
    String chemin, {
    Json filtres = const {},
    Object? corps,
    Duration? delai,
    bool octets = false,
  }) async {
    try {
      final reponse = await _dio.request<dynamic>(
        chemin,
        data: corps,
        queryParameters: {
          for (final MapEntry(:key, :value) in filtres.entries)
            if (value != null && value != '') key: value,
        },
        options: Options(
          method: methode,
          receiveTimeout: delai,
          responseType: octets ? ResponseType.bytes : null,
          headers: {if (_acces != null) 'Authorization': 'Bearer $_acces'},
        ),
      );
      return reponse.data;
    } on DioException catch (erreur) {
      final reponse = erreur.response;
      throw ApiException(switch (reponse?.data) {
        {'code': final String code} => code,
        _ when reponse == null => ApiException.injoignable,
        _ => 'inconnu',
      }, reponse?.statusCode);
    }
  }
}

extension TraduireErreurs<T> on Future<T> {
  /// Remplace un refus attendu du serveur par l’exception de l’application.
  Future<T> siRefus(Map<String, Exception> exceptions) async {
    try {
      return await this;
    } on ApiException catch (erreur) {
      throw exceptions[erreur.code] ?? erreur;
    }
  }
}

/// Date et heure du serveur, à l’heure de l’appareil.
DateTime? lireDate(dynamic valeur) =>
    valeur == null ? null : DateTime.parse(valeur as String).toLocal();

/// Jour sans heure, comme 2026-12-23.
String ecrireJour(DateTime date) => date.toIso8601String().substring(0, 10);

/// Change quand le serveur ne reconnaît plus la session.
final sessionPerdueProvider = NotifierProvider<SessionPerdue, int>(
  SessionPerdue.new,
);

class SessionPerdue extends Notifier<int> {
  @override
  int build() => 0;

  void signaler() => state++;
}

final apiProvider = Provider(
  (ref) => Api(
    ref.watch(coffreProvider),
    siSessionPerdue: ref.watch(sessionPerdueProvider.notifier).signaler,
  ),
);
