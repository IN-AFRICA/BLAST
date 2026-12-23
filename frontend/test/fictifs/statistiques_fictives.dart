import 'package:blast/features/campagnes/campagne.dart';
import 'package:blast/features/statistiques/statistiques_repository.dart';

import 'campagnes_fictives.dart';

class StatistiquesFictives implements StatistiquesRepository {
  StatistiquesFictives(this._campagnes);

  final CampagnesFictives _campagnes;

  @override
  Future<Statistiques> lire(Periode periode) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final debut = DateTime.now().subtract(Duration(days: periode.jours));
    final campagnes = [
      for (final c in _campagnes.lancees)
        if (c.lanceeLe!.isAfter(debut)) c,
    ]..sort((a, b) => b.lanceeLe!.compareTo(a.lanceeLe!));
    return (
      total: campagnes.fold(const Bilan(), (total, c) => total + c.bilan),
      campagnes: campagnes,
    );
  }
}
