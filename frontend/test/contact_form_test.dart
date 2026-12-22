import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blast/features/contacts/contact.dart';
import 'package:blast/features/contacts/contact_form_page.dart';
import 'package:blast/features/contacts/contacts_fictifs.dart';

import 'lancer.dart';

Future<void> _ouvrir(
  WidgetTester tester, [
  Size ecran = const Size(1280, 1000),
]) async {
  await lancer(tester, enregistre: {'langue': 'fr'}, ecran: ecran);
  await tester.tap(find.text('Contacts'));
  await tester.pumpAndSettle();
}

Finder _champ(String libelle) => find.widgetWithText(TextFormField, libelle);

Future<void> _appuyer(WidgetTester tester, Finder cible) async {
  // Laisse finir le défilement vers le champ en cours de saisie.
  await tester.pumpAndSettle();
  await tester.ensureVisible(cible);
  await tester.pumpAndSettle();
  await tester.tap(cible);
  await tester.pumpAndSettle();
}

Future<void> _enregistrer(WidgetTester tester) =>
    _appuyer(tester, find.text('Enregistrer'));

void main() {
  test('Une adresse désabonnée reste bloquée après suppression', () async {
    final depot = ContactsFictifs();
    final desabonne = (await depot.chercher(
      const FiltreContacts(statut: StatutContact.desabonne),
    )).contacts.first;
    await depot.supprimer(desabonne.id);
    expect(await depot.trouver(desabonne.id), isNull);

    final revenu = await depot.enregistrer(
      Contact(id: '', email: desabonne.email, nom: 'De retour'),
    );
    expect(revenu.statut, StatutContact.desabonne);
    expect(revenu.id, isNot(desabonne.id));
  });

  test('Corriger une adresse en rebond rend le contact joignable, mais pas '
      'celle d’une personne désabonnée', () async {
    final depot = ContactsFictifs();
    Future<StatutContact> corriger(StatutContact statut) async {
      final contact = (await depot.chercher(FiltreContacts(statut: statut)))
          .contacts
          .first;
      final corrige = await depot.enregistrer(
        Contact(
          id: contact.id,
          email: '${statut.name}@corrige.example',
          nom: contact.nom,
        ),
      );
      return corrige.statut;
    }

    expect(await corriger(StatutContact.rebond), StatutContact.actif);
    expect(await corriger(StatutContact.desabonne), StatutContact.desabonne);
  });

  testWidgets('Ajouter un contact sur téléphone', (tester) async {
    await _ouvrir(tester, const Size(360, 640));
    await tester.tap(find.byTooltip('Ajouter'));
    await tester.pumpAndSettle();

    await _enregistrer(tester);
    expect(find.text('Cette adresse n’est pas valide.'), findsOneWidget);

    // Adresse d’un contact existant, en majuscules.
    await tester.enterText(
      _champ('Adresse e-mail'),
      'ALINE.BANZA@minesduplateau.example',
    );
    await _enregistrer(tester);
    // L’erreur est ramenée à l’écran, au dessus du bouton.
    expect(
      find.text('Un autre contact a déjà cette adresse.').hitTestable(),
      findsOneWidget,
    );

    await tester.enterText(_champ('Adresse e-mail'), 'zoe@test.example');
    await tester.enterText(_champ('Prénom'), 'Zoé');
    await tester.enterText(_champ('Nom'), 'Essai');
    // « securite » reprend l’écriture existante ; tapé sans valider.
    await tester.enterText(
      find.widgetWithText(TextField, 'Autre centre d’intérêt'),
      'securite',
    );
    await _enregistrer(tester);

    expect(find.text('Contact enregistré.'), findsOneWidget);
    expect(find.text('Zoé Essai'), findsOneWidget);
    expect(find.text('Sécurité', skipOffstage: false), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('65 contacts'), findsOneWidget);
  });

  testWidgets('Modifier un contact, avec une suggestion', (tester) async {
    await _ouvrir(tester);
    await tester.tap(find.text('Aline Banza'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Modifier'));
    await tester.pumpAndSettle();
    // La preuve du consentement existe déjà : elle ne se modifie pas.
    expect(find.text('Oui, et je peux le prouver'), findsNothing);

    await tester.enterText(_champ('Ville'), 'kol');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kolwezi'));
    await tester.pumpAndSettle();
    await _enregistrer(tester);
    expect(find.byType(ContactFormPage), findsNothing);
    expect(find.text('Kolwezi'), findsOneWidget);
    expect(find.text('Lubumbashi'), findsNothing);
  });

  testWidgets('Quitter un formulaire modifié demande confirmation', (
    tester,
  ) async {
    await _ouvrir(tester);
    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();
    await tester.enterText(_champ('Prénom'), 'Zoé');
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Annuler').last);
    await tester.pumpAndSettle();
    expect(find.byType(ContactFormPage), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abandonner'));
    await tester.pumpAndSettle();
    expect(find.byType(ContactFormPage), findsNothing);
    expect(find.text('64 contacts'), findsOneWidget);
  });

  testWidgets('Quitter un formulaire intact ne demande rien', (tester) async {
    await _ouvrir(tester);
    await tester.tap(find.text('Aline Banza'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Modifier'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Fiche du contact'), findsOneWidget);
  });

  testWidgets('Supprimer un contact demande confirmation', (tester) async {
    await _ouvrir(tester);
    await tester.tap(find.text('Aline Banza'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
    await tester.pumpAndSettle();
    expect(find.text('Contact supprimé.'), findsOneWidget);
    expect(find.text('63 contacts'), findsOneWidget);
    expect(find.text('Aline Banza'), findsNothing);
  });
}
