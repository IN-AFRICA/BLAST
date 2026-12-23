import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'lancer.dart';

void main() {
  testWidgets(
    'L’accueil est en français si Blast ne parle pas la langue de l’appareil',
    (tester) async {
      tester.platformDispatcher.localesTestValue = const [Locale('ln')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await lancer(tester);
      expect(find.text('Accueil'), findsOneWidget);
      expect(find.text('Campagnes récentes'), findsOneWidget);
    },
  );

  testWidgets('La langue choisie dans les paramètres est gardée', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('fr')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final preferences = await lancer(tester);

    await tester.tap(find.byTooltip('Paramètres'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Langue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Language saved.'), findsOneWidget);
    expect(preferences.getString('langue'), 'en');

    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Device language'));
    await tester.pumpAndSettle();
    expect(find.text('Paramètres'), findsOneWidget);
    expect(preferences.getString('langue'), isNull);
  });

  testWidgets('Une langue enregistrée s’applique au démarrage', (tester) async {
    await lancer(tester, enregistre: {'langue': 'en'});
    expect(find.text('Recent campaigns'), findsOneWidget);
  });
}
