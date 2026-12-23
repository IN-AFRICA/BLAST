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

/// Ce qui distingue les destinataires qu’on compare.
enum Axe { province, pays, secteur, categorie, segment }

/// Résultats des destinataires qui ont cette valeur ; vide si elle manque.
typedef LigneComparaison = ({String valeur, Bilan bilan});

abstract interface class StatistiquesRepository {
  Future<Statistiques> lire(Periode periode);

  /// Les groupes qui ont reçu le plus de messages en tête.
  Future<List<LigneComparaison>> comparer(Periode periode, Axe axe);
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

final comparaisonProvider = FutureProvider.autoDispose
    .family<List<LigneComparaison>, ({Periode periode, Axe axe})>((ref, choix) {
      ref.watch(revisionContactsProvider);
      return ref
          .watch(statistiquesRepositoryProvider)
          .comparer(choix.periode, choix.axe);
    });
