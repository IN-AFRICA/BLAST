import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api.dart';
import '../campagnes/campagne.dart';
import '../contacts/contacts_repository.dart';
import 'statistiques_api.dart';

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

final statistiquesRepositoryProvider = Provider<StatistiquesRepository>(
  (ref) => StatistiquesApi(ref.watch(apiProvider)),
);

final statistiquesProvider = FutureProvider.autoDispose
    .family<Statistiques, Periode>((ref, periode) {
      // Augmente aussi à chaque lot envoyé.
      ref.watch(revisionContactsProvider);
      return ref.watch(statistiquesRepositoryProvider).lire(periode);
    });
