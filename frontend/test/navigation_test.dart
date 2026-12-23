import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:blast/core/navigation/barre_laterale.dart';
import 'package:blast/core/navigation/coquille.dart';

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
      ('Documents', 'Rapport annuel'),
      ('Statistiques', 'Taux de clic par campagne'),
      ('Administration', 'gestion@blast.example'),
      ('Paramètres', 'Double authentification'),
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

  testWidgets('Sur téléphone, une section à part se quitte par le retour', (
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

    for (final (section, contenu) in [
      ('Segments', 'Entreprises minières du Katanga'),
      ('Modèles', 'Nouvelles du mois'),
      ('Documents', 'Rapport annuel'),
      ('Administration', 'gestion@blast.example'),
    ]) {
      await tester.tap(find.byTooltip('Plus'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(section));
      await tester.pumpAndSettle();
      expect(find.text(contenu), findsOneWidget, reason: section);
      expect(find.byType(NavigationBar), findsNothing, reason: section);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Formation pour les mines'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    }
  });

  testWidgets(
    'Sur téléphone, un écran avec un retour n’a pas la barre du bas',
    (tester) async {
      await lancer(
        tester,
        ecran: const Size(360, 640),
        enregistre: {'langue': 'fr'},
      );
      final router = GoRouter.of(tester.element(find.byType(Coquille)));
      for (final (adresse, section) in [
        ('/contacts/1', '/contacts'),
        ('/contacts/nouveau', '/contacts'),
        ('/contacts/import', '/contacts'),
        ('/contacts/bloquees', '/contacts'),
        ('/contacts/1/historique', '/contacts/1'),
        ('/campagnes/1', '/campagnes'),
        ('/campagnes/nouvelle', '/campagnes'),
      ]) {
        router.go(adresse);
        await attendre(tester);
        expect(find.byType(NavigationBar), findsNothing, reason: adresse);

        await tester.tap(find.byType(BackButton));
        await attendre(tester);
        expect(router.state.uri.path, section);
        expect(
          find.byType(NavigationBar),
          section == '/contacts/1' ? findsNothing : findsOneWidget,
          reason: section,
        );
      }

      // Un écran plus profond garde la place entière en revenant d’un cran.
      router.go('/contacts/1/modifier');
      await attendre(tester);
      await tester.tap(find.byType(BackButton));
      await attendre(tester);
      expect(router.state.uri.path, '/contacts/1');
      expect(find.byType(NavigationBar), findsNothing);
    },
  );

  testWidgets('Le retour du téléphone remonte sans empiler les sections', (
    tester,
  ) async {
    await lancer(
      tester,
      ecran: const Size(360, 640),
      enregistre: {'langue': 'fr'},
    );
    final router = GoRouter.of(tester.element(find.byType(Coquille)));
    String adresse() => router.state.uri.path;

    // Le même écran, ouvert deux fois, ne laisse qu’un seul retour.
    await tester.tap(find.text('Statistiques'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Contacts').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Plus'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Modèles'));
      await tester.pumpAndSettle();
      if (i == 0) {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(adresse(), '/contacts');
      }
    }
    await tester.tap(find.text('Nouvelles du mois'));
    await tester.pumpAndSettle();
    expect(adresse(), startsWith('/modeles/'));

    for (final attendue in ['/modeles', '/contacts', '/']) {
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(adresse(), attendue);
    }
    // Depuis l’accueil, le retour quitte Blast.
    expect(await tester.binding.handlePopRoute(), isFalse);
  });
}
