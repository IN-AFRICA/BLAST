import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blast/core/api/api.dart';
import 'package:blast/core/api/coffre.dart';
import 'package:blast/features/campagnes/campagnes_api.dart';

class _CoffreEnMemoire implements Coffre {
  String? valeur;

  @override
  Future<String?> lire() async => valeur;

  @override
  Future<void> garder(String renouvellement) async => valeur = renouvellement;

  @override
  Future<void> vider() async => valeur = null;
}

/// Serveur dont le jeton d’accès s’appelle « acces1 », puis « acces2 »…
class _Serveur implements HttpClientAdapter {
  int numero = 0;
  bool expire = false;
  bool ferme = false;
  bool coupe = false;
  String envoye = '';
  final appels = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions demande,
    Stream<Uint8List>? corps,
    Future<void>? _,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final chemin = demande.uri.path.replaceFirst('/api/v1/', '');
    appels.add(chemin);
    if (demande.data is FormData) {
      envoye = latin1.decode([await for (final m in corps!) ...m]);
    }
    if (coupe) {
      throw DioException.connectionError(
        requestOptions: demande,
        reason: 'coupé',
      );
    }
    if (chemin.startsWith('auth/')) {
      if (ferme) return _json({'code': 'sessionExpiree'}, 401);
      expire = false;
      numero++;
      return _json({'acces': 'acces$numero', 'renouvellement': 'r$numero'});
    }
    if (expire || demande.headers['Authorization'] != 'Bearer acces$numero') {
      return _json({'code': 'jetonExpire'}, 401);
    }
    return chemin == 'users/9'
        ? _json({'code': 'introuvable'}, 404)
        : _json({'recherche': demande.uri.query});
  }

  static ResponseBody _json(Json corps, [int statut = 200]) =>
      ResponseBody.fromString(
        jsonEncode(corps),
        statut,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}

void main() {
  late _CoffreEnMemoire coffre;
  late _Serveur serveur;
  late Api api;
  late int pertes;

  setUp(() async {
    coffre = _CoffreEnMemoire();
    serveur = _Serveur();
    pertes = 0;
    api = Api(
      coffre,
      siSessionPerdue: () => pertes++,
      dio: Dio()..httpClientAdapter = serveur,
    );
    await api.identifier('login', {});
    serveur.appels.clear();
  });

  test(
    'Des appels simultanés ne renouvellent la session qu’une fois',
    () async {
      serveur.expire = true;
      await Future.wait([for (var i = 0; i < 4; i++) api.get('users')]);
      expect(serveur.appels.where((a) => a == 'auth/refresh'), hasLength(1));
      expect(coffre.valeur, 'r2');
      expect(pertes, 0);
    },
  );

  test('Un fichier repart en entier après un renouvellement', () async {
    serveur.expire = true;
    await api.televerser(
      'documents',
      (nom: 'a.pdf', octets: Uint8List.fromList(latin1.encode('CONTENU'))),
      {'nom': 'Contrat'},
    );
    expect(serveur.appels, ['documents', 'auth/refresh', 'documents']);
    expect(serveur.envoye, contains('CONTENU'));
    expect(serveur.envoye, contains('Contrat'));
  });

  test('Une session refusée par le serveur se ferme', () async {
    serveur
      ..expire = true
      ..ferme = true;
    await expectLater(api.get('users'), throwsA(isA<ApiException>()));
    expect(pertes, 1);
    expect(coffre.valeur, isNull);
  });

  test('Une coupure du réseau garde la session', () async {
    serveur.coupe = true;
    await expectLater(
      api.get('users'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'injoignable')),
    );
    await expectLater(api.rouvrir(), throwsA(isA<ApiException>()));
    expect(pertes, 0);
    expect(coffre.valeur, 'r1');
  });

  test(
    'Un renouvellement en retard ne rouvre pas une session fermée',
    () async {
      serveur.expire = true;
      final appel = expectLater(api.get('users'), throwsA(isA<ApiException>()));
      // Le jeton est refusé, le renouvellement part, puis on se déconnecte.
      while (serveur.appels.isEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
      await api.oublier();
      await appel;
      expect(coffre.valeur, isNull);
      expect(pertes, 0);
    },
  );

  test('Les filtres vides ne partent pas', () async {
    final reponse = await api.get('users', {'a': null, 'b': '', 'page': 0});
    expect((reponse as Json)['recherche'], 'page=0');
  });

  test('Un élément absent ou un id fantaisiste rend null', () async {
    expect(await api.trouver('users', '9'), isNull);
    serveur.appels.clear();
    expect(await api.trouver('users', '../audit'), isNull);
    expect(serveur.appels, isEmpty);
  });

  test('Un segment supprimé ne devient pas « tous les contacts »', () {
    final json = {
      'id': '1',
      'nom': 'Essai',
      'etat': 'brouillon',
      'tous_contacts': false,
      'segment_id': null,
      'bilan': {
        for (final cle in [
          'destinataires', 'envoyes', 'ignores', 'rebonds', //
          'ouverts', 'cliques', 'desabonnes', 'plaintes',
        ])
          cle: 0,
      },
    };
    expect(lireCampagne(json).segmentId, isNotNull);
    expect(lireCampagne({...json, 'tous_contacts': true}).segmentId, isNull);
  });
}
