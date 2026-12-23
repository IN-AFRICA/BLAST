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
}
