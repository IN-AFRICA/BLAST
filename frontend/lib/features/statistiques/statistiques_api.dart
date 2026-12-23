import '../../core/api/api.dart';
import '../campagnes/campagnes_api.dart';
import 'statistiques_repository.dart';

class StatistiquesApi implements StatistiquesRepository {
  const StatistiquesApi(this._api);

  final Api _api;

  @override
  Future<Statistiques> lire(Periode periode) async {
    final json = await _api.get('stats', {'jours': periode.jours}) as Json;
    return (
      total: lireBilan(json['total'] as Json),
      campagnes: [for (final Json c in json['campagnes']) lireCampagne(c)],
    );
  }

  @override
  Future<List<LigneComparaison>> comparer(Periode periode, Axe axe) async => [
    for (final Json l in await _api.get('stats/breakdown', {
      'jours': periode.jours,
      'axe': axe.name,
    }))
      (valeur: l['valeur'] as String, bilan: lireBilan(l['bilan'] as Json)),
  ];
}
