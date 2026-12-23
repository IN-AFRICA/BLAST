import '../../core/api/api.dart';
import 'segment.dart';
import 'segments_repository.dart';

class SegmentsApi implements SegmentsRepository {
  const SegmentsApi(this._api);

  final Api _api;

  @override
  Future<List<Segment>> lister() async => [
    for (final Json s in await _api.get('segments')) _lire(s),
  ];

  @override
  Future<Segment?> trouver(String id) async {
    final json = await _api.trouver('segments', id);
    return json == null ? null : _lire(json);
  }

  @override
  Future<Segment> enregistrer(Segment segment) async {
    final corps = {'nom': segment.nom, 'regles': _ecrire(segment.regles)};
    final json = segment.id.isEmpty
        ? await _api.post('segments', corps)
        : await _api.put('segments/${segment.id}', corps);
    return _lire(json as Json);
  }

  @override
  Future<void> supprimer(String id) => _api.delete('segments/$id');

  @override
  Future<Audience> compter(Groupe regles) async => lireAudience(
    await _api.post('segments/preview', {'regles': _ecrire(regles)}) as Json,
  );
}

Audience lireAudience(Json json) =>
    (total: json['total'] as int, joignables: json['joignables'] as int);

Segment _lire(Json json) => Segment(
  id: json['id'] as String,
  nom: json['nom'] as String,
  regles: _lireRegle(json['regles'] as Json) as Groupe,
  audience: lireAudience(json['audience'] as Json),
);

Regle _lireRegle(Json json) => json.containsKey('liaison')
    ? Groupe(
        liaison: Liaison.values.byName(json['liaison'] as String),
        regles: [for (final Json r in json['regles']) _lireRegle(r)],
      )
    : Condition(
        champ: ChampSegment.values.byName(json['champ'] as String),
        valeurs: List<String>.from(json['valeurs'] as List),
      );

Json _ecrire(Regle regle) => switch (regle) {
  Groupe(:final liaison, :final regles) => {
    'liaison': liaison.name,
    'regles': [for (final r in regles) _ecrire(r)],
  },
  Condition(:final champ, :final valeurs) => {
    'champ': champ.name,
    'valeurs': valeurs,
  },
};
