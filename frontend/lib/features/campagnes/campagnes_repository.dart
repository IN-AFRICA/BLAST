import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../administration/journal.dart';
import '../contacts/contacts_repository.dart';
import '../modeles/modeles_repository.dart';
import '../segments/segments_repository.dart';
import 'campagne.dart';
import 'campagnes_fictives.dart';

abstract interface class CampagnesRepository {
  static const parPage = 25;

  /// La plus récente en tête.
  Future<List<Campagne>> lister();

  /// Null si la campagne n’existe pas.
  Future<Campagne?> trouver(String id);

  /// Ajoute la campagne si son id est vide, modifie le brouillon sinon.
  Future<Campagne> enregistrer(Campagne campagne);

  /// Un brouillon seulement : une campagne lancée garde son historique.
  Future<void> supprimer(String id);

  Future<void> envoyerTest(String id, List<String> adresses);

  /// Maintenant, ou à la date donnée. Le message est figé tout de suite, la
  /// liste des destinataires au départ.
  Future<void> lancer(String id, {DateTime? quand});

  Future<void> suspendre(String id);

  Future<void> reprendre(String id);

  /// Arrête l’envoi pour de bon, ou ramène une campagne programmée à l’état de
  /// brouillon.
  Future<void> annuler(String id);

  Future<PageEnvois> destinataires(String id, {EtatEnvoi? etat, int page = 0});
}

/// PROVISOIRE : données fictives, à remplacer par l’API Django.
final campagnesFictivesProvider = Provider(
  (ref) => CampagnesFictives(
    ref.watch(contactsFictifsProvider),
    ref.watch(segmentsFictifsProvider),
    ref.watch(modelesFictifsProvider),
    ref.watch(journalFictifProvider),
  ),
);

final campagnesRepositoryProvider = Provider<CampagnesRepository>(
  (ref) => ref.watch(campagnesFictivesProvider),
);

final campagnesProvider = FutureProvider.autoDispose<List<Campagne>>((ref) {
  ref.watch(revisionContactsProvider);
  return ref.watch(campagnesRepositoryProvider).lister();
});

/// Une campagne, relue régulièrement tant qu’elle peut avancer toute seule.
final campagneProvider = FutureProvider.autoDispose.family<Campagne?, String>((
  ref,
  id,
) async {
  Timer? relire;
  ref.onDispose(() => relire?.cancel());
  final campagne = await ref.watch(campagnesRepositoryProvider).trouver(id);
  if (!ref.mounted) return campagne;
  final delai = switch (campagne?.etat) {
    EtatCampagne.enCours => const Duration(seconds: 3),
    EtatCampagne.programmee => const Duration(seconds: 30),
    _ => null,
  };
  if (delai != null) relire = Timer(delai, ref.invalidateSelf);
  return campagne;
});

final destinatairesProvider = FutureProvider.autoDispose
    .family<PageEnvois, ({String id, EtatEnvoi? etat, int page})>((
      ref,
      demande,
    ) async {
      // La liste suit la progression de la campagne.
      final depot = ref.watch(campagnesRepositoryProvider);
      await ref.watch(campagneProvider(demande.id).future);
      return depot.destinataires(
        demande.id,
        etat: demande.etat,
        page: demande.page,
      );
    });
