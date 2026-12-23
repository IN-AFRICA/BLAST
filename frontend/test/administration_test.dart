import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blast/core/auth/auth_service.dart';
import 'package:blast/core/auth/role.dart';
import 'package:blast/core/texte.dart';
import 'package:blast/features/administration/utilisateurs.dart';

import 'fictifs/auth_fictif.dart';
import 'fictifs/journal_fictif.dart';
import 'fictifs/utilisateurs_fictifs.dart';
import 'lancer.dart';

Future<void> _ouvrir(WidgetTester tester, {String? onglet}) async {
  await lancer(
    tester,
    enregistre: {'langue': 'fr'},
    ecran: const Size(1280, 1000),
  );
  await tester.tap(find.text('Administration'));
  await attendre(tester);
  if (onglet != null) {
    await tester.tap(find.text(onglet));
    await attendre(tester);
  }
}

void main() {
  test('Il reste toujours un administrateur actif', () async {
    final depot = UtilisateursFictifs(JournalFictif(() => ''));
    expect(
      depot.modifier('1', role: Role.analyste, actif: true),
      throwsA(isA<DernierAdministrateur>()),
    );
    await depot.modifier('2', role: Role.administrateur, actif: true);
    await depot.modifier('1', role: Role.administrateur, actif: false);
    expect(depot.parEmail('admin@blast.example')!.actif, isFalse);
  });

  test('Un compte désactivé ne se connecte plus', () async {
    final journal = JournalFictif(() => '');
    final utilisateurs = UtilisateursFictifs(journal);
    await utilisateurs.modifier('3', role: Role.analyste, actif: false);
    expect(
      AuthServiceFictif(
        utilisateurs,
        journal,
      ).connecter(email: 'analyse@blast.example', motDePasse: 'mot-de-passe'),
      throwsA(isA<IdentifiantsInvalides>()),
    );
  });

  test('Un domaine s’écrit sans protocole ni arobase', () {
    expect(domaineValide('news.exemple.com'), isTrue);
    for (final faux in [
      'exemple',
      'https://exemple.com',
      'a@b.com',
      '-a.com',
    ]) {
      expect(domaineValide(faux), isFalse, reason: faux);
    }
  });

  testWidgets('Inviter une personne, puis la retrouver au journal', (
    tester,
  ) async {
    await _ouvrir(tester);
    await tester.tap(find.text('Inviter'));
    await attendre(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Nouveau Compte');
    await tester.enterText(
      find.byType(TextFormField).last,
      'analyse@blast.example',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Inviter').last);
    await attendre(tester);
    expect(find.text('Un compte utilise déjà cette adresse.'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).last,
      'nouveau@blast.example',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Inviter').last);
    await attendre(tester);
    expect(find.text('Nouveau Compte'), findsOneWidget);

    await tester.tap(find.text('Journal d’audit'));
    await attendre(tester);
    expect(find.text('nouveau@blast.example'), findsOneWidget);
    expect(find.textContaining('test@example.com, le '), findsOneWidget);

    await tester.tap(find.byTooltip('Action'));
    await attendre(tester);
    await tester.tap(find.widgetWithText(MenuItemButton, 'Campagne lancée'));
    await attendre(tester);
    expect(find.text('nouveau@blast.example'), findsNothing);
    expect(find.text('Lettre d’information n° 3'), findsOneWidget);
  });

  testWidgets('Envoyer un lien de mot de passe depuis un compte', (
    tester,
  ) async {
    await _ouvrir(tester);
    await tester.tap(find.text('Compte gestionnaire'));
    await attendre(tester);
    await tester.tap(find.text('Envoyer un lien pour changer le mot de passe'));
    await attendre(tester);
    expect(find.text('Lien envoyé'), findsOneWidget);
  });

  testWidgets('Ajouter un domaine, puis le vérifier', (tester) async {
    await _ouvrir(tester, onglet: 'Domaines d’envoi');
    expect(find.text('Vérifié'), findsOneWidget);
    await tester.tap(find.text('Ajouter'));
    await attendre(tester);
    await tester.enterText(find.byType(TextField), 'news.exemple.example');
    await tester.tap(find.text('Ajouter').last);
    await attendre(tester);
    expect(find.text('À configurer'), findsOneWidget);

    await tester.ensureVisible(find.text('Vérifier').last);
    await attendre(tester);
    await tester.tap(find.text('Vérifier').last);
    await attendre(tester);
    expect(find.text('À configurer'), findsNothing);
  });
}
