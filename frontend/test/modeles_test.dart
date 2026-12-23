import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blast/features/contacts/contact.dart';
import 'package:blast/features/modeles/insertion.dart';
import 'package:blast/features/modeles/modele_form_page.dart';
import 'package:blast/features/modeles/variables.dart';

import 'lancer.dart';

const _zoe = Contact(
  id: '1',
  email: 'zoe@test.example',
  prenom: 'Zoé',
  nom: '<b>Essai</b>\nBcc: x@y.example',
);

Future<void> _ouvrir(WidgetTester tester, Size ecran) async {
  await lancer(tester, enregistre: {'langue': 'fr'}, ecran: ecran);
  if (ecran.width < 768) {
    await tester.tap(find.byTooltip('Plus'));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text('Modèles'));
  await tester.pumpAndSettle();
}

Finder _champ(String libelle) => find.widgetWithText(TextFormField, libelle);

Future<void> _appuyer(WidgetTester tester, Finder cible) async {
  await tester.pumpAndSettle();
  await tester.ensureVisible(cible);
  await tester.pumpAndSettle();
  await tester.tap(cible);
  await tester.pumpAndSettle();
}

String _texte(WidgetTester tester, String libelle) =>
    tester.widget<TextFormField>(_champ(libelle)).controller!.text;

void main() {
  group('Variables', () {
    test('Une valeur manquante prend le texte prévu, ou rien', () {
      expect(personnaliserObjet('{{ prenom | à vous }}', _zoe), 'Zoé');
      expect(personnaliserObjet('Pour {{ville|vous}}', _zoe), 'Pour vous');
      expect(personnaliserObjet('Pour {{ville}}.', _zoe), 'Pour .');
    });

    test('Les données d’un contact n’ajoutent ni HTML ni en-tête', () {
      expect(
        personnaliserHtml('<p>{{nom}}</p>', _zoe),
        contains('&lt;b&gt;Essai'),
      );
      expect(personnaliserObjet('{{nom}}', _zoe), isNot(contains('\n')));
    });

    test('Les fautes sont repérées', () {
      expect(erreurVariables('{{prenom}} {{ville|ici}} { }'), isNull);
      expect(erreurVariables('{{prnom}}'), 'prnom');
      expect(erreurVariables('{{prenom}'), '');
      expect(erreurVariables('prenom}}'), '');
    });
  });

  test('La version texte garde les liens, les listes et les paragraphes', () {
    expect(
      texteBrut(
        '<style>p{color:red}</style><h1>Bonjour &amp; merci</h1>\n'
        '<p>Un\n  texte.<br>Suite</p><ul><li>Un</li><li>Deux</li></ul>'
        '<p><a href="https://a.example">Voir</a> '
        '<a href="https://b.example">https://b.example</a></p>'
        '<script>alert(1)</script>',
      ),
      'Bonjour & merci\n\nUn texte.\nSuite\n\n* Un\n* Deux\n\n'
      'Voir (https://a.example) https://b.example',
    );
  });

  test('Une balise entoure la sélection, ou un texte à remplacer', () {
    final choisi = entourer(
      const TextEditingValue(
        text: 'un deux',
        selection: TextSelection(baseOffset: 7, extentOffset: 3),
      ),
      avant: '<b>',
      apres: '</b>',
      defaut: 'x',
    );
    expect(choisi.text, 'un <b>deux</b>');
    expect(choisi.selection.textInside(choisi.text), 'deux');

    final sansCurseur = entourer(
      const TextEditingValue(text: 'un'),
      avant: '<b>',
      apres: '</b>',
      defaut: 'x',
    );
    expect(sansCurseur.text, 'un<b>x</b>');
  });

  testWidgets('Créer un modèle sur téléphone, avec aperçu', (tester) async {
    await _ouvrir(tester, const Size(360, 640));
    await _appuyer(tester, find.text('Créer'));
    await _appuyer(tester, find.text('HTML').first);
    await tester.enterText(_champ('Nom du modèle'), 'Essai');
    await tester.enterText(_champ('Objet du message'), 'Bonjour {{prnom}}');
    await _appuyer(tester, find.byTooltip('Paragraphe'));
    expect(_texte(tester, 'Contenu en HTML'), '<p>Votre texte</p>\n');

    // L’erreur ramène de l’aperçu au champ à corriger.
    await _appuyer(tester, find.text('Aperçu'));
    expect(find.text('Bonjour {{prnom}}'), findsOneWidget);
    await _appuyer(tester, find.text('Enregistrer'));
    expect(
      find.text('La variable {{prnom}} n’existe pas.').hitTestable(),
      findsOneWidget,
    );

    await tester.enterText(_champ('Objet du message'), 'Bonjour ');
    await _appuyer(tester, find.byTooltip('Insérer une variable').first);
    await tester.tap(find.widgetWithText(MenuItemButton, 'Prénom'));
    await tester.pumpAndSettle();
    expect(_texte(tester, 'Objet du message'), 'Bonjour {{prenom}}');

    await _appuyer(tester, find.text('Aperçu'));
    expect(find.text('Bonjour Aline'), findsOneWidget);

    await _appuyer(tester, find.text('Enregistrer'));
    expect(find.text('Modèle enregistré.'), findsOneWidget);
    expect(find.text('Objet : Bonjour {{prenom}}'), findsOneWidget);
  });

  testWidgets('Sur bureau, l’aperçu suit la saisie et le contact choisi', (
    tester,
  ) async {
    await _ouvrir(tester, const Size(1280, 900));
    await _appuyer(tester, find.text('Invitation à une formation'));
    expect(
      find.text('Aline, une formation pour Mines du Plateau'),
      findsOneWidget,
    );
    await _appuyer(tester, find.text('Informations manquantes'));
    expect(find.text('Bonjour, une formation pour vous'), findsOneWidget);

    await tester.enterText(
      _champ('Contenu en HTML'),
      '<p>{{prenom|Vous}} &amp; <a href="https://a.example">nous</a></p>',
    );
    await _appuyer(tester, find.text('Version texte'));
    expect(find.text('Vous & nous (https://a.example)'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abandonner'));
    await tester.pumpAndSettle();
    expect(find.byType(ModeleFormPage), findsNothing);
  });

  testWidgets('Supprimer un modèle', (tester) async {
    await _ouvrir(tester, const Size(1280, 900));
    await _appuyer(tester, find.text('Nouvelles du mois'));
    await _appuyer(tester, find.byTooltip('Supprimer'));
    await _appuyer(tester, find.widgetWithText(FilledButton, 'Supprimer'));
    expect(find.text('Modèle supprimé.'), findsOneWidget);
    expect(find.text('Nouvelles du mois'), findsNothing);
  });
}
