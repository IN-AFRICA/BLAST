import '../../core/api/api.dart';
import 'journal.dart';

class JournalApi implements JournalRepository {
  const JournalApi(this._api);

  final Api _api;

  @override
  Future<PageAudit> lire({ActionAudit? action, int page = 0}) async {
    final json =
        await _api.get('audit', {'action': action?.name, 'page': page}) as Json;
    return (
      total: json['total'] as int,
      entrees: [
        for (final Json e in json['resultats'])
          (
            date: lireDate(e['date'])!,
            auteur: e['auteur'] as String,
            action: ActionAudit.values.byName(e['action'] as String),
            objet: e['objet'] as String,
          ),
      ],
    );
  }
}
