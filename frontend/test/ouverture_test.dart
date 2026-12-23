import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blast/core/brand/ouverture.dart';

void main() {
  Widget ouverture({required bool prete, bool animee = true}) => MaterialApp(
    home: Ouverture(
      prete: prete,
      animee: animee,
      child: const Text('Application'),
    ),
  );

  Finder scene() => find.bySemanticsLabel('Blast');

  Future<void> avancer(WidgetTester tester, Duration duree) async {
    const pas = Duration(milliseconds: 40);
    for (var ecoule = Duration.zero; ecoule < duree; ecoule += pas) {
      await tester.pump(pas);
    }
  }

  testWidgets('L’ouverture attend la session, puis laisse la place', (
    tester,
  ) async {
    await tester.pumpWidget(ouverture(prete: false));
    await avancer(tester, const Duration(seconds: 5));
    expect(find.text('Application'), findsNothing);
    expect(scene(), findsOneWidget);

    await tester.pumpWidget(ouverture(prete: true));
    await tester.pump();
    expect(find.text('Application'), findsOneWidget);
    expect(scene(), findsOneWidget);

    await avancer(tester, const Duration(seconds: 1));
    expect(scene(), findsNothing);
    // Plus rien ne tourne derrière l’application.
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('Un appui abrège l’ouverture', (tester) async {
    await tester.pumpWidget(ouverture(prete: true));
    await tester.tap(scene());
    await avancer(tester, const Duration(milliseconds: 1600));
    expect(scene(), findsNothing);
  });

  testWidgets('Sans animation, le logo s’efface dès que tout est prêt', (
    tester,
  ) async {
    await tester.pumpWidget(ouverture(prete: true, animee: false));
    await avancer(tester, const Duration(milliseconds: 900));
    expect(scene(), findsNothing);
    expect(find.text('Application'), findsOneWidget);
  });
}
