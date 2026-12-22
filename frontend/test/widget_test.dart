import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:blast/core/settings/langue.dart';
import 'package:blast/main.dart';

Future<SharedPreferences> _lancer(
  WidgetTester tester,
  Map<String, Object> enregistre,
) async {
  SharedPreferences.setMockInitialValues(enregistre);
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [preferencesProvider.overrideWithValue(preferences)],
      child: const BlastApp(),
    ),
  );
  await tester.pumpAndSettle();
  return preferences;
}

void main() {
  testWidgets(
    'L’accueil est en français si Blast ne parle pas la langue de l’appareil',
    (tester) async {
      tester.platformDispatcher.localesTestValue = const [Locale('ln')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await _lancer(tester, {});
      expect(find.text('Accueil'), findsOneWidget);
      expect(find.text('La diffusion d’e-mails d’IN AFRICA.'), findsOneWidget);
    },
  );

  testWidgets('La langue choisie dans les paramètres est gardée', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('fr')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final preferences = await _lancer(tester, {});

    await tester.tap(find.byTooltip('Paramètres'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Language saved.'), findsOneWidget);
    expect(preferences.getString('langue'), 'en');

    await tester.tap(find.text('Device language'));
    await tester.pumpAndSettle();
    expect(find.text('Paramètres'), findsOneWidget);
    expect(preferences.getString('langue'), isNull);
  });

  testWidgets('Une langue enregistrée s’applique au démarrage', (tester) async {
    await _lancer(tester, {'langue': 'en'});
    expect(find.text('IN AFRICA’s email broadcasting.'), findsOneWidget);
  });
}
