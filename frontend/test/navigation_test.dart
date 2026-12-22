import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:blast/core/navigation/barre_laterale.dart';
import 'package:blast/core/settings/langue.dart';
import 'package:blast/main.dart';

Future<void> _lancer(WidgetTester tester, Size ecran) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = ecran;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'langue': 'fr'});
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [preferencesProvider.overrideWithValue(preferences)],
      child: const BlastApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Sur bureau, la barre latérale ouvre chaque section', (
    tester,
  ) async {
    await _lancer(tester, const Size(1280, 800));
    final barre = find.byType(BarreLaterale);

    for (final (section, contenu) in [
      ('Contacts', 'Aucun contact'),
      ('Segments', 'Aucun segment'),
      ('Campagnes', 'Aucune campagne'),
      ('Modèles', 'Aucun modèle'),
      ('Statistiques', 'Aucune statistique'),
      ('Administration', 'Aucun utilisateur'),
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
    await _lancer(tester, const Size(800, 600));
    expect(find.text('Segments'), findsNothing);
    await tester.tap(find.byTooltip('Segments'));
    await tester.pumpAndSettle();
    expect(find.text('Aucun segment'), findsOneWidget);
  });

  testWidgets('Sur téléphone, les autres sections sont sous « Plus »', (
    tester,
  ) async {
    await _lancer(tester, const Size(360, 640));
    expect(find.byType(BarreLaterale), findsNothing);

    await tester.tap(find.text('Campagnes'));
    await tester.pumpAndSettle();
    expect(find.text('Aucune campagne'), findsOneWidget);

    await tester.tap(find.text('Plus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modèles'));
    await tester.pumpAndSettle();
    expect(find.text('Aucun modèle'), findsOneWidget);

    final bas = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bas.selectedIndex, 4);
  });
}
