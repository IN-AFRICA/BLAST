import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:blast/core/fichiers.dart';
import 'package:blast/core/navigation/coquille.dart';
import 'package:blast/features/modeles/apercu_modele.dart';
import 'package:blast/features/modeles/blocs/bloc_message.dart';
import 'package:blast/features/modeles/blocs/blocs_controller.dart';
import 'package:blast/features/modeles/blocs/rendu_bloc.dart';
import 'package:blast/features/modeles/blocs/texte_enrichi.dart';
import 'package:blast/features/modeles/insertion.dart';

import 'lancer.dart';

const _fr = {'langue': 'fr'};
const _telephone = Size(360, 640);
const _bureau = Size(1280, 1600);

Future<GoRouter> _ouvrir(
  WidgetTester tester,
  Size ecran,
  String adresse, {
  FichierChoisi? fichier,
}) async {
  await lancer(
    tester,
    enregistre: _fr,
    ecran: ecran,
    remplacements: [
      selecteurFichierProvider.overrideWithValue((_) async => fichier),
    ],
  );
  final router = GoRouter.of(tester.element(find.byType(Coquille)));
  router.go(adresse);
  await attendre(tester);
  return router;
}

Future<void> _appuyer(WidgetTester tester, Finder cible) async {
  await tester.ensureVisible(cible);
  await tester.pumpAndSettle();
  await tester.tap(cible);
  await attendre(tester);
}

Finder _bloc(String type) => find.bySemanticsLabel(RegExp('^$type'));

List<TypeBloc> _types(WidgetTester tester) => [
  for (final r in tester.widgetList<RenduBloc>(find.byType(RenduBloc)))
    r.bloc.type,
];

void main() {
  test('Un bloc garde ses champs, et sait ce qui lui manque', () {
    final bouton = BlocMessage(TypeBloc.bouton, const {'texte': 'Voir'});
    expect(bouton.erreur, ErreurBloc.lien);
    final complet = bouton.avec('lien', 'https://e.example');
    expect(complet.erreur, isNull);
    expect(BlocMessage.lire(complet.ecrire()).ecrire(), complet.ecrire());
    expect(bouton.lien, 'https://');

    expect(BlocMessage(TypeBloc.document).erreur, ErreurBloc.texte);
    expect(BlocMessage(TypeBloc.image).erreur, isNull);
    expect(
      BlocMessage(TypeBloc.image, const {'lien': 'javascript:x'}).erreur,
      ErreurBloc.lien,
    );
    expect(
      BlocMessage(TypeBloc.duo, const {'titre': '{{prnom}}'}).erreur,
      ErreurBloc.variable,
    );
  });

  test('Les blocs se déplacent, se copient et se rétablissent', () {
    final c = BlocsController([
      for (final t in ['a', 'b', 'c'])
        BlocMessage(TypeBloc.texte, {'texte': t}),
    ]);
    String ordre() => c.blocs.map((b) => b.texte).join();
    c.deplacer(0, 2);
    expect(ordre(), 'bca');
    c.deplacer(0, -1);
    expect(ordre(), 'bca');

    c.choisir(c.places.first.cle);
    c.ajouter(c.places.first.bloc);
    expect(ordre(), 'bbca');
    expect(c.choisi, c.places[1].cle);

    final place = c.places[2];
    c.retirer(place.cle);
    expect((ordre(), c.choisi), ('bba', null));
    c.remettre(2, place);
    expect(ordre(), 'bbca');
  });

  test('La mise en forme garde le texte exact pendant la saisie', () {
    const texte =
        'Un **mot *fort*** et [ici](https://e.example) {{prenom|à}} *';
    String lire(List<InlineSpan> morceaux) =>
        TextSpan(children: morceaux).toPlainText();
    expect(lire(enrichir(texte, avecMarques: true)), texte);
    expect(lire(enrichir(texte)), 'Un mot fort et ici prenom *');
    expect(lire(enrichir('*a **b** c* ***d***')), 'a b c d');
    expect(lire(enrichir('2 * 3 ** 4')), '2 * 3 ** 4');
  });

  test('Une liste se met et s’enlève sur les lignes choisies', () {
    const valeur = TextEditingValue(
      text: 'un\ndeux\ntrois',
      selection: TextSelection(baseOffset: 4, extentOffset: 9),
    );
    final liste = basculerListe(valeur);
    expect(liste.text, 'un\n- deux\n- trois');
    final tout = liste.copyWith(
      selection: const TextSelection(baseOffset: 4, extentOffset: 14),
    );
    expect(basculerListe(tout).text, valeur.text);
    expect(basculerListe(TextEditingValue.empty).text, '- ');
  });

  testWidgets('Composer un message sur téléphone', (tester) async {
    final router = await _ouvrir(tester, _telephone, '/modeles');
    await _appuyer(tester, find.text('Créer'));
    await _appuyer(tester, find.text('Message vide'));
    expect(_types(tester), [TypeBloc.titre, TypeBloc.texte]);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nom du modèle'),
      'Essai',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Objet du message'),
      'Bonjour',
    );

    await _appuyer(tester, _bloc('Titre').first);
    await tester.enterText(
      find.widgetWithText(TextField, 'Titre').last,
      'Grande nouvelle',
    );
    await tester.pumpAndSettle();
    expect(find.text('Grande nouvelle', findRichText: true), findsWidgets);
    await tester.tapAt(const Offset(180, 20));
    await attendre(tester);

    await _appuyer(tester, find.text('Ajouter un bloc'));
    await _appuyer(tester, find.text('Bouton'));
    await tester.enterText(
      find.widgetWithText(TextField, 'Texte du bouton'),
      'Je participe',
    );
    await tester.tapAt(const Offset(180, 20));
    await attendre(tester);
    expect(_types(tester).last, TypeBloc.bouton);

    // Le lien manque : le bloc le dit, et rien n’est enregistré.
    await _appuyer(tester, find.text('Enregistrer'));
    expect(find.textContaining('Entrez une adresse complète'), findsOneWidget);
    await _appuyer(tester, _bloc('Bouton').first);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Adresse du lien'),
      'https://e.example',
    );
    await tester.tapAt(const Offset(180, 20));
    await attendre(tester);

    await _appuyer(tester, find.text('Aperçu'));
    expect(find.byType(ApercuModele), findsOneWidget);
    await _appuyer(tester, find.text('Enregistrer'));
    expect(router.state.uri.path, '/modeles');
    expect(find.text('Essai'), findsOneWidget);
  });

  testWidgets('Sur bureau, le panneau règle, déplace et supprime', (
    tester,
  ) async {
    await _ouvrir(
      tester,
      _bureau,
      '/modeles/nouveau/nouvelles',
      fichier: (nom: 'salon.png', octets: Uint8List(4)),
    );
    expect(_types(tester), [
      TypeBloc.image,
      TypeBloc.titre,
      TypeBloc.texte,
      TypeBloc.duo,
      TypeBloc.bouton,
    ]);

    await _appuyer(tester, _bloc('Image').first);
    await _appuyer(tester, find.text('Choisir une image'));
    expect(find.text('Changer l’image'), findsOneWidget);
    await _appuyer(tester, find.byTooltip('Descendre'));
    expect(_types(tester).take(2), [TypeBloc.titre, TypeBloc.image]);

    await _appuyer(tester, find.byTooltip('Ajouter après'));
    await _appuyer(tester, find.text('Trait'));
    expect(_types(tester)[2], TypeBloc.separateur);
    await _appuyer(tester, find.byTooltip('Supprimer'));
    expect(_types(tester), hasLength(5));
    await _appuyer(tester, find.text('Rétablir'));
    expect(_types(tester)[2], TypeBloc.separateur);

    final poignees = find.byIcon(Icons.drag_indicator);
    final geste = await tester.startGesture(tester.getCenter(poignees.first));
    await tester.pump(const Duration(milliseconds: 50));
    await geste.moveBy(const Offset(0, 40));
    await tester.pump(const Duration(milliseconds: 300));
    await geste.moveBy(const Offset(0, 560));
    await tester.pump(const Duration(milliseconds: 300));
    await geste.up();
    await tester.pumpAndSettle();
    expect(_types(tester).first, TypeBloc.image);
  });

  testWidgets('Un message par blocs peut passer en HTML', (tester) async {
    await _ouvrir(tester, _bureau, '/modeles/nouveau/vide');
    await _appuyer(tester, find.text('Passer en HTML'));
    await _appuyer(tester, find.widgetWithText(FilledButton, 'Passer en HTML'));
    expect(find.text('Contenu en HTML'), findsOneWidget);
    expect(find.byType(RenduBloc), findsNothing);
  });

  testWidgets('Copier un modèle ne touche pas l’original', (tester) async {
    await _ouvrir(tester, _bureau, '/modeles/nouveau');
    await _appuyer(tester, find.text('Nouvelles du mois'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nom du modèle'),
      'Nouvelles de janvier',
    );
    await _appuyer(tester, find.text('Enregistrer'));
    expect(find.text('Nouvelles de janvier'), findsOneWidget);
    expect(find.text('Nouvelles du mois'), findsOneWidget);
  });

  testWidgets('Un départ inconnu le dit', (tester) async {
    await _ouvrir(tester, _telephone, '/modeles/nouveau/rien');
    expect(find.text('Modèle introuvable'), findsOneWidget);
  });
}
