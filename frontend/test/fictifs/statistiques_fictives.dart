import 'package:blast/features/campagnes/campagne.dart';
import 'package:blast/features/statistiques/statistiques_repository.dart';

import 'campagnes_fictives.dart';
import 'contacts_fictifs.dart';

class StatistiquesFictives implements StatistiquesRepository {
  StatistiquesFictives(this._campagnes, this._contacts);

  final CampagnesFictives _campagnes;
  final ContactsFictifs _contacts;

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

  @override
  Future<List<LigneComparaison>> comparer(Periode periode, Axe axe) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final debut = DateTime.now().subtract(Duration(days: periode.jours));
    final contacts = {for (final c in _contacts.tous) c.id: c};
    final groupes = <String, List<Envoi>>{};
    for (final (campagne, envois) in _campagnes.resultats) {
      if (!campagne.lanceeLe!.isAfter(debut)) continue;
      for (final envoi in envois) {
        final contact = contacts[envoi.contactId];
        final valeur = switch (axe) {
          Axe.province => contact?.province,
          Axe.pays => contact?.pays,
          Axe.secteur => contact?.secteur,
          Axe.categorie => contact?.categorie,
          Axe.segment => campagne.segmentNom,
        };
        groupes.putIfAbsent(valeur ?? '', () => []).add(envoi);
      }
    }
    return [
      for (final MapEntry(:key, :value) in groupes.entries)
        (valeur: key, bilan: CampagnesFictives.bilan(value)),
    ]..sort((a, b) => b.bilan.envoyes.compareTo(a.bilan.envoyes));
  }
}
