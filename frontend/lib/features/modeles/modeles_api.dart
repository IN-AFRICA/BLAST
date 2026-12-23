import '../../core/api/api.dart';
import 'modele.dart';
import 'modeles_repository.dart';

class ModelesApi implements ModelesRepository {
  const ModelesApi(this._api);

  final Api _api;

  @override
  Future<List<Modele>> lister() async => [
    for (final Json m in await _api.get('templates')) _lire(m),
  ];

  @override
  Future<Modele?> trouver(String id) async {
    final json = await _api.trouver('templates', id);
    return json == null ? null : _lire(json);
  }

  @override
  Future<Modele> enregistrer(Modele modele) async {
    final corps = {
      'nom': modele.nom,
      'objet': modele.objet,
      'html': modele.html,
    };
    final json = modele.id.isEmpty
        ? await _api.post('templates', corps)
        : await _api.put('templates/${modele.id}', corps);
    return _lire(json as Json);
  }

  @override
  Future<void> supprimer(String id) => _api.delete('templates/$id');
}

Modele _lire(Json json) => Modele(
  id: json['id'] as String,
  nom: json['nom'] as String,
  objet: json['objet'] as String,
  html: json['html'] as String,
  modifieLe: lireDate(json['modifie_le']),
);
