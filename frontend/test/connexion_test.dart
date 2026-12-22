import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:blast/features/connexion/connexion_page.dart';

import 'lancer.dart';

const _fr = {'langue': 'fr'};

Future<void> _remplir(
  WidgetTester tester,
  String email,
  String motDePasse,
) async {
  await tester.enterText(find.byType(TextFormField).first, email);
  await tester.enterText(find.byType(TextFormField).last, motDePasse);
  await tester.tap(find.text('Se connecter'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Sans session, Blast demande de se connecter', (tester) async {
    await lancer(tester, enregistre: _fr, connecte: false);
    expect(find.byType(ConnexionPage), findsOneWidget);

    await _remplir(tester, 'pas une adresse', '');
    expect(find.text('Cette adresse n’est pas valide.'), findsOneWidget);
    expect(find.text('Entrez votre mot de passe.'), findsOneWidget);

    await _remplir(tester, 'test@example.com', 'court');
    expect(find.text('Adresse ou mot de passe incorrect.'), findsOneWidget);

    await _remplir(tester, 'test@example.com', 'mot-de-passe');
    expect(find.byType(ConnexionPage), findsNothing);
    expect(find.text('Accueil'), findsOneWidget);
  });

  testWidgets('Après la connexion, on revient à l’adresse demandée', (
    tester,
  ) async {
    await lancer(tester, enregistre: _fr, connecte: false);
    GoRouter.of(tester.element(find.byType(ConnexionPage))).go('/contacts');
    await tester.pumpAndSettle();
    expect(find.byType(ConnexionPage), findsOneWidget);

    await _remplir(tester, 'test@example.com', 'mot-de-passe');
    expect(find.text('Rechercher un contact'), findsOneWidget);
  });

  testWidgets('Se déconnecter ferme la session, sans adresse de retour', (
    tester,
  ) async {
    await lancer(tester, enregistre: _fr);
    await tester.tap(find.byTooltip('Paramètres'));
    await tester.pumpAndSettle();
    expect(find.text('Connecté avec test@example.com'), findsOneWidget);
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    expect(find.byType(ConnexionPage), findsOneWidget);

    await _remplir(tester, 'autre@example.com', 'mot-de-passe');
    expect(find.text('Accueil'), findsOneWidget);
  });
}
