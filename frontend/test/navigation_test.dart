import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blast/core/navigation/barre_laterale.dart';

import 'lancer.dart';

void main() {
  testWidgets('Sur bureau, la barre latérale ouvre chaque section', (
    tester,
  ) async {
    await lancer(
      tester,
      ecran: const Size(1280, 800),
      enregistre: {'langue': 'fr'},
    );
    final barre = find.byType(BarreLaterale);

    for (final (section, contenu) in [
      ('Contacts', 'Rechercher un contact'),
      ('Segments', 'Entreprises minières du Katanga'),
      ('Campagnes', 'Formation pour les mines'),
      ('Modèles', 'Nouvelles du mois'),
      ('Statistiques', 'Taux de clic par campagne'),
      ('Administration', 'gestion@blast.example'),
      ('Paramètres', 'Langue de l’appareil'),
    ]) {
      await tester.tap(
        find.descendant(of: barre, matching: find.text(section)),
      );
      await tester.pumpAndSettle();
      expect(find.text(contenu), findsOneWidget, reason: section);
    }
  });

  testWidgets('Sur tablette, la barre latérale est réduite aux icônes', (
    tester,
  ) async {
    await lancer(
      tester,
      ecran: const Size(800, 600),
      enregistre: {'langue': 'fr'},
    );
    expect(find.text('Segments'), findsNothing);
    await tester.tap(find.byTooltip('Segments'));
    await tester.pumpAndSettle();
    expect(find.text('Entreprises minières du Katanga'), findsOneWidget);
  });

  testWidgets('Sur téléphone, les autres sections sont sous « Plus »', (
    tester,
  ) async {
    await lancer(
      tester,
      ecran: const Size(360, 640),
      enregistre: {'langue': 'fr'},
    );
    expect(find.byType(BarreLaterale), findsNothing);

    await tester.tap(find.text('Campagnes'));
    await tester.pumpAndSettle();
    expect(find.text('Formation pour les mines'), findsOneWidget);

    await tester.tap(find.text('Plus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modèles'));
    await tester.pumpAndSettle();
    expect(find.text('Nouvelles du mois'), findsOneWidget);

    final bas = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bas.selectedIndex, 4);
  });
}
