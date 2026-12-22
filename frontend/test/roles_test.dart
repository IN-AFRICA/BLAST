import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:blast/core/auth/role.dart';
import 'package:blast/core/navigation/coquille.dart';

import 'lancer.dart';

void main() {
  test('Chaque rôle a les droits prévus au plan', () {
    expect(Role.administrateur.peut(Droit.exporterContacts), isTrue);
    for (final droit in [Droit.exporterContacts, Droit.administrer]) {
      expect(Role.gestionnaire.peut(droit), isFalse);
    }
    expect(Role.gestionnaire.peut(Droit.gererCampagnes), isTrue);
    expect(Droit.values.where(Role.analyste.peut), [Droit.voirStatistiques]);
  });

  testWidgets('Un analyste ne voit que les statistiques', (tester) async {
    await lancer(
      tester,
      enregistre: {'langue': 'fr'},
      ecran: const Size(1280, 800),
      role: Role.analyste,
    );
    expect(find.text('Statistiques'), findsWidgets);
    for (final section in ['Contacts', 'Campagnes', 'Administration']) {
      expect(find.text(section), findsNothing, reason: section);
    }

    // Une adresse tapée à la main ne contourne pas le menu.
    final router = GoRouter.of(tester.element(find.byType(Coquille)));
    for (final adresse in ['/contacts/1', '/administration', '/campagnes/3']) {
      router.go(adresse);
      await tester.pumpAndSettle();
      expect(router.state.uri.toString(), '/', reason: adresse);
    }
  });

  testWidgets('Sur téléphone, l’analyste garde accueil, statistiques et plus', (
    tester,
  ) async {
    await lancer(
      tester,
      enregistre: {'langue': 'fr'},
      ecran: const Size(360, 640),
      role: Role.analyste,
    );
    expect(find.byType(NavigationDestination), findsNWidgets(3));
    await tester.tap(find.text('Plus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paramètres'));
    await tester.pumpAndSettle();
    expect(find.text('test@example.com, Analyste'), findsOneWidget);
  });
}
