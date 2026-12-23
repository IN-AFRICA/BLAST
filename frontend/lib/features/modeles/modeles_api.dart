import '../../core/api/api.dart';
import '../../core/fichiers.dart';
import 'blocs/bloc_message.dart';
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
      if (modele.blocs case final blocs?)
        'blocs': [for (final b in blocs) b.ecrire()]
      else
        'html': modele.html,
    };
    final json = modele.id.isEmpty
        ? await _api.post('templates', corps)
        : await _api.put('templates/${modele.id}', corps);
    return _lire(json as Json);
  }

  @override
  Future<void> supprimer(String id) => _api.delete('templates/$id');

  @override
  Future<List<Depart>> bibliotheque() async => [
    for (final Json d in await _api.get('templates/library'))
      (
        cle: d['cle'] as String,
        nom: d['nom'] as String,
        objet: d['objet'] as String,
        blocs: lireBlocs(d['blocs'] as List),
      ),
  ];

  @override
  Future<String> rendre(List<BlocMessage> blocs) async {
    final json = await _api.post('templates/render', {
      'blocs': [for (final b in blocs) b.ecrire()],
    }) as Json;
    return json['html'] as String;
  }

  @override
  Future<String> ajouterImage(FichierChoisi fichier) async =>
      (await _api.televerser('images', fichier))['url'] as String;
}

Modele _lire(Json json) => Modele(
  id: json['id'] as String,
  nom: json['nom'] as String,
  objet: json['objet'] as String,
  html: json['html'] as String,
  blocs: switch (json['blocs']) {
    final List blocs => lireBlocs(blocs),
    _ => null,
  },
  modifieLe: lireDate(json['modifie_le']),
);
