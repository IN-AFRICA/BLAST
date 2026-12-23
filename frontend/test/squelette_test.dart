import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blast/core/ui/squelette.dart';
import 'package:blast/l10n/app_localizations.dart';

void main() {
  Widget ecran(AsyncValue<String?> valeur, {VoidCallback? onReessayer}) =>
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Chargement(
            valeur,
            squelette: const SqueletteCartes(),
            onReessayer: onReessayer ?? () {},
            contenu: Text.new,
            absent: const Text('Introuvable'),
          ),
        ),
      );

  testWidgets('Le squelette laisse la place au contenu, en fondu', (
    tester,
  ) async {
    await tester.pumpWidget(ecran(const AsyncLoading()));
    // Les textes traduits arrivent une image plus tard.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(Squelette), findsOneWidget);
    expect(find.bySemanticsLabel('Chargement en cours'), findsOneWidget);

    await tester.pumpWidget(ecran(const AsyncData('Contenu')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Contenu'), findsOneWidget);
    expect(find.byType(Squelette), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(Squelette), findsNothing);
  });

  testWidgets('Un échec propose de réessayer', (tester) async {
    var essais = 0;
    await tester.pumpWidget(
      ecran(
        AsyncError(Exception(), StackTrace.empty),
        onReessayer: () => essais++,
      ),
    );
    await tester.tap(find.text('Réessayer'));
    expect(essais, 1);
  });

  testWidgets('Un élément absent a son propre message', (tester) async {
    await tester.pumpWidget(ecran(const AsyncData(null)));
    expect(find.text('Introuvable'), findsOneWidget);
  });

  testWidgets('Le reflet s’arrête si le système réduit les animations', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(ecran(const AsyncLoading()));
    await tester.pumpAndSettle();
    expect(find.byType(Squelette), findsOneWidget);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
