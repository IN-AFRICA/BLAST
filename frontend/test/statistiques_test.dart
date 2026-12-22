import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blast/core/auth/role.dart';
import 'package:blast/features/campagnes/campagne.dart';
import 'package:blast/features/campagnes/campagnes_fictives.dart';
import 'package:blast/features/contacts/contacts_fictifs.dart';
import 'package:blast/features/modeles/modeles_fictifs.dart';
import 'package:blast/features/segments/segments_fictifs.dart';
import 'package:blast/features/statistiques/statistiques_page.dart';
import 'package:blast/features/statistiques/statistiques_repository.dart';

import 'lancer.dart';

const _fr = {'langue': 'fr'};

void main() {
  test('Les taux se calculent sur les messages remis', () {
    const bilan = Bilan(envoyes: 100, rebonds: 20, cliques: 8);
    expect(bilan.remis, 80);
    expect(bilan.tauxDe(bilan.cliques), 0.1);
    expect(bilan.tauxRebond, 0.2);
    expect(const Bilan().tauxDe(0), isNull);
    expect((bilan + bilan).envoyes, 200);
  });

  test('La période ne garde que ses campagnes', () async {
    final contacts = ContactsFictifs();
    final depot = StatistiquesFictives(
      CampagnesFictives(contacts, SegmentsFictifs(contacts), ModelesFictifs()),
    );
    for (final (periode, nombre) in [
      (Periode.mois, 1),
      (Periode.trimestre, 2),
      (Periode.annee, 3),
    ]) {
      final stats = await depot.lire(periode);
      expect(stats.campagnes, hasLength(nombre));
      expect(
        stats.total.envoyes,
        stats.campagnes.fold(0, (n, c) => n + c.bilan.envoyes),
      );
    }
  });

  testWidgets('L’alerte suit les seuils de plaintes', (tester) async {
    for (final (plaintes, texte) in [
      (0, null),
      (1, 'Plaintes à surveiller'),
      (3, 'Trop de plaintes'),
    ]) {
      await lancer(
        tester,
        enregistre: _fr,
        ecran: const Size(1280, 900),
        remplacements: [
          statistiquesProvider.overrideWith(
            (ref, _) async => (
              total: Bilan(envoyes: 1000, plaintes: plaintes),
              campagnes: <Campagne>[],
            ),
          ),
        ],
      );
      expect(find.byType(AlertePlaintes), findsOneWidget);
      for (final t in ['Plaintes à surveiller', 'Trop de plaintes']) {
        expect(find.text(t), t == texte ? findsOneWidget : findsNothing);
      }
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Changer de période change la liste', (tester) async {
    await lancer(tester, enregistre: _fr, ecran: const Size(1280, 1400));
    await tester.tap(find.text('Statistiques'));
    await attendre(tester);
    expect(find.text('Lettre d’information n° 2'), findsNWidgets(2));
    await tester.tap(find.text('30 derniers jours'));
    await attendre(tester);
    expect(find.text('Lettre d’information n° 2'), findsNothing);
    expect(find.text('Lettre d’information n° 3'), findsNWidgets(2));
  });

  testWidgets('L’accueil s’adapte au rôle et tient sur un téléphone', (
    tester,
  ) async {
    await lancer(tester, enregistre: _fr, ecran: const Size(360, 640));
    expect(find.text('Créer une campagne'), findsOneWidget);
    expect(find.text('Campagnes récentes'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    await lancer(
      tester,
      enregistre: _fr,
      ecran: const Size(360, 640),
      role: Role.analyste,
    );
    expect(find.text('Envoyés'), findsOneWidget);
    expect(find.text('Créer une campagne'), findsNothing);
    expect(find.text('Campagnes récentes'), findsNothing);
  });
}
