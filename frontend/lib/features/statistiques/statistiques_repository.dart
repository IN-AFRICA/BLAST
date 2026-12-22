import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../campagnes/campagne.dart';
import '../campagnes/campagnes_fictives.dart';
import '../campagnes/campagnes_repository.dart';
import '../contacts/contacts_repository.dart';

enum Periode {
  mois(30),
  trimestre(90),
  annee(365);

  const Periode(this.jours);
  final int jours;
}

/// Campagnes lancées pendant une période, la plus récente en tête, et leur
/// somme.
typedef Statistiques = ({Bilan total, List<Campagne> campagnes});

abstract interface class StatistiquesRepository {
  Future<Statistiques> lire(Periode periode);
}

/// PROVISOIRE : calculées sur les campagnes fictives.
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

final statistiquesRepositoryProvider = Provider<StatistiquesRepository>(
  (ref) => StatistiquesFictives(ref.watch(campagnesFictivesProvider)),
);

final statistiquesProvider = FutureProvider.autoDispose
    .family<Statistiques, Periode>((ref, periode) {
      // Augmente aussi à chaque lot envoyé.
      ref.watch(revisionContactsProvider);
      return ref.watch(statistiquesRepositoryProvider).lire(periode);
    });
