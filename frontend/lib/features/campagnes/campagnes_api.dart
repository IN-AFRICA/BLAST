import '../../core/api/api.dart';
import '../modeles/modele.dart';
import '../segments/segments_api.dart';
import 'campagne.dart';
import 'campagnes_repository.dart';

class CampagnesApi implements CampagnesRepository {
  const CampagnesApi(this._api);

  final Api _api;

  @override
  Future<List<Campagne>> lister() async => [
    for (final Json c in await _api.get('campaigns')) lireCampagne(c),
  ];

  @override
  Future<Campagne?> trouver(String id) async {
    final json = await _api.trouver('campaigns', id);
    return json == null ? null : lireCampagne(json);
  }

  @override
  Future<Campagne> enregistrer(Campagne campagne) async {
    final corps = {
      'nom': campagne.nom,
      'modele': campagne.modeleId,
      'tous_contacts': campagne.segmentId == null,
      'segment': campagne.segmentId,
      'par_lot': campagne.parLot,
      'pause_minutes': campagne.pauseMinutes,
    };
    final json = campagne.id.isEmpty
        ? await _api.post('campaigns', corps)
        : await _api.put('campaigns/${campagne.id}', corps);
    return lireCampagne(json as Json);
  }

  @override
  Future<void> supprimer(String id) => _api.delete('campaigns/$id');

  @override
  Future<void> envoyerTest(String id, List<String> adresses) =>
      _api.post('campaigns/$id/test', {'adresses': adresses});

  @override
  Future<void> lancer(String id, {DateTime? quand}) => _api.post(
    'campaigns/$id/schedule',
    {'quand': quand?.toUtc().toIso8601String()},
  );

  @override
  Future<void> suspendre(String id) => _api.post('campaigns/$id/pause');

  @override
  Future<void> reprendre(String id) => _api.post('campaigns/$id/resume');

  @override
  Future<void> annuler(String id) => _api.post('campaigns/$id/cancel');

  @override
  Future<PageEnvois> destinataires(
    String id, {
    EtatEnvoi? etat,
    int page = 0,
  }) async {
    final json = await _api.get('campaigns/$id/recipients', {
      'etat': etat?.name,
      'page': page,
    }) as Json;
    return (
      total: json['total'] as int,
      envois: [
        for (final Json e in json['resultats'])
          Envoi(
            // Null si la fiche a été supprimée depuis.
            contactId: e['contact_id'] as String? ?? '',
            nom: e['nom'] as String,
            email: e['email'] as String,
            etat: EtatEnvoi.values.byName(e['etat'] as String),
            ouvert: e['ouvert'] as bool,
            clique: e['clique'] as bool,
            desabonne: e['desabonne'] as bool,
            plainte: e['plainte'] as bool,
          ),
      ],
    );
  }
}

/// Lit aussi le résumé des statistiques, qui n’a ni message ni destinataires.
Campagne lireCampagne(Json json) => Campagne(
  id: json['id'] as String,
  nom: json['nom'] as String,
  modeleId: json['modele_id'] as String? ?? '',
  // Un segment supprimé ne doit pas devenir « tous les contacts ».
  segmentId: json['tous_contacts'] == true
      ? null
      : json['segment_id'] as String? ?? '',
  segmentNom: json['segment_nom'] as String?,
  parLot: json['par_lot'] as int? ?? 500,
  pauseMinutes: json['pause_minutes'] as int? ?? 10,
  parHeure: json['par_heure'] as int? ?? 0,
  etat: EtatCampagne.values.byName(json['etat'] as String),
  message: switch (json['message']) {
    final Json m => Modele(
      id: json['modele_id'] as String? ?? '',
      nom: m['nom'] as String,
      objet: m['objet'] as String,
      html: m['html'] as String,
      modifieLe: lireDate(m['modifie_le']),
    ),
    _ => null,
  },
  audience: switch (json['audience']) {
    final Json a => lireAudience(a),
    _ => null,
  },
  testeeLe: lireDate(json['testee_le']),
  programmeePour: lireDate(json['programmee_pour']),
  lanceeLe: lireDate(json['lancee_le']),
  termineeLe: lireDate(json['terminee_le']),
  bilan: lireBilan(json['bilan'] as Json),
);

Bilan lireBilan(Json json) => Bilan(
  destinataires: json['destinataires'] as int,
  envoyes: json['envoyes'] as int,
  ignores: json['ignores'] as int,
  rebonds: json['rebonds'] as int,
  ouverts: json['ouverts'] as int,
  cliques: json['cliques'] as int,
  desabonnes: json['desabonnes'] as int,
  plaintes: json['plaintes'] as int,
);
