import '../../core/api/api.dart';
import 'domaines.dart';

class DomainesApi implements DomainesRepository {
  const DomainesApi(this._api);

  final Api _api;

  @override
  Future<List<Domaine>> lister() async => [
    for (final Json d in await _api.get('domains'))
      Domaine(
        id: d['id'] as String,
        nom: d['nom'] as String,
        dns: [
          for (final Json e in d['dns'])
            (
              role: e['role'] as String,
              nom: e['nom'] as String,
              valeur: e['valeur'] as String,
              verifie: e['verifie'] as bool,
            ),
        ],
      ),
  ];

  @override
  Future<void> ajouter(String nom) => _api
      .post('domains', {'nom': nom})
      .siRefus(const {'domaineExistant': DomaineExistant()});

  @override
  Future<void> verifier(String id) => _api.post('domains/$id/verify');

  @override
  Future<void> supprimer(String id) => _api.delete('domains/$id');
}
