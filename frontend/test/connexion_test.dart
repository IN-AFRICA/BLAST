import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:blast/core/confidentialite.dart';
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

  testWidgets('Un refus ne déplace pas les champs et garde le clavier', (
    tester,
  ) async {
    for (final ecran in const [Size(360, 640), Size(1280, 800)]) {
      await lancer(tester, enregistre: _fr, connecte: false, ecran: ecran);
      final champs = find.byType(TextFormField);
      final avant = tester.getTopLeft(champs.first);
      await tester.enterText(champs.first, 'test@example.com');
      await tester.enterText(champs.last, 'court');

      for (var essai = 0; essai < 2; essai++) {
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          find.text('Adresse ou mot de passe incorrect.'),
          essai == 0 ? findsNothing : findsOneWidget,
        );
        expect(tester.getTopLeft(champs.first), avant);
        await tester.pumpAndSettle();
        expect(find.text('Adresse ou mot de passe incorrect.'), findsOneWidget);
        expect(tester.getTopLeft(champs.first), avant);
        expect(tester.testTextInput.isVisible, isTrue);
      }
      await tester.pumpWidget(const SizedBox());
    }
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
    expect(find.text('test@example.com'), findsOneWidget);
    expect(find.text('Administrateur'), findsOneWidget);
    await tester.ensureVisible(find.text('Se déconnecter'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.byType(ConnexionPage), findsNothing);

    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Se déconnecter').last);
    await tester.pump();
    // Pendant le fondu, l’écran quitté garde son contenu.
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(ConnexionPage), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('test@example.com'), findsNothing);
    expect(find.text('Se déconnecter'), findsNothing);

    await _remplir(tester, 'autre@example.com', 'mot-de-passe');
    expect(find.text('Accueil'), findsOneWidget);
  });

  testWidgets('Avec la double authentification, un code est demandé', (
    tester,
  ) async {
    await lancer(
      tester,
      enregistre: _fr,
      connecte: false,
      ecran: const Size(360, 800),
    );
    await _remplir(tester, 'admin@blast.example', 'mot-de-passe');
    expect(find.text('Code de vérification'), findsOneWidget);

    Future<void> code(String valeur) async {
      await tester.enterText(find.byType(TextFormField), valeur);
      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();
    }

    await code('123');
    expect(find.text('Entrez les 6 chiffres du code.'), findsOneWidget);
    await code('000000');
    expect(find.text('Ce code n’est pas valide.'), findsOneWidget);
    await code('123456');
    expect(find.byType(ConnexionPage), findsNothing);
  });

  testWidgets('Cinq échecs bloquent même le bon mot de passe', (tester) async {
    await lancer(tester, enregistre: _fr, connecte: false);
    for (var i = 0; i < 5; i++) {
      await _remplir(tester, 'test@example.com', 'court');
    }
    await _remplir(tester, 'test@example.com', 'mot-de-passe');
    expect(find.textContaining('Trop d’essais'), findsOneWidget);
  });

  testWidgets('La double authentification s’active avec un code juste', (
    tester,
  ) async {
    await lancer(tester, enregistre: _fr, ecran: const Size(1280, 900));
    await tester.tap(find.text('Paramètres'));
    await attendre(tester);
    await tester.tap(find.text('Double authentification'));
    await attendre(tester);
    await tester.enterText(find.byType(TextField), '000000');
    await tester.tap(find.text('Activer'));
    await attendre(tester);
    expect(find.text('Ce code n’est pas valide.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Activer'));
    await attendre(tester);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });

  testWidgets('La page de confidentialité s’ouvre avec ou sans session', (
    tester,
  ) async {
    final pages = <Uri>[];
    for (final (connecte, ecran) in const [
      (false, Size(360, 640)),
      (false, Size(1280, 800)),
      (true, Size(360, 640)),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await lancer(
        tester,
        enregistre: _fr,
        connecte: connecte,
        ecran: ecran,
        remplacements: [
          ouvrirPageProvider.overrideWithValue((page) async {
            pages.add(page);
            return true;
          }),
        ],
      );
      if (connecte) {
        await tester.tap(find.text('Paramètres'));
        await attendre(tester);
      }
      final lien = find.text('Confidentialité');
      await tester.ensureVisible(lien);
      await tester.pumpAndSettle();
      await tester.tap(lien);
      await tester.pumpAndSettle();
    }
    expect(pages, hasLength(3));
    for (final page in pages) {
      expect((page.path, page.fragment), ('/confidentialite', 'fr'));
    }
  });
}
