import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blast/features/contacts/contact.dart';
import 'package:blast/features/segments/segment.dart';
import 'package:blast/features/segments/segment_form_page.dart';
import 'package:blast/features/segments/segment_libelles.dart';
import 'package:blast/features/segments/segments_fictifs.dart';
import 'package:blast/l10n/app_localizations_fr.dart';

import 'lancer.dart';

Condition _secteur(String valeur) => Condition(valeurs: [valeur]);
Condition _ville(List<String> valeurs) =>
    Condition(champ: ChampSegment.ville, valeurs: valeurs);

Future<void> _ouvrir(WidgetTester tester, Size ecran) async {
  await lancer(tester, enregistre: {'langue': 'fr'}, ecran: ecran);
  if (ecran.width < 768) {
    await tester.tap(find.text('Plus'));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text('Segments'));
  await tester.pumpAndSettle();
}

/// Appuie, puis attend le calcul différé de l’audience.
Future<void> _appuyer(WidgetTester tester, Finder cible) async {
  await tester.pumpAndSettle();
  await tester.ensureVisible(cible);
  await tester.pumpAndSettle();
  await tester.tap(cible);
  await tester.pump(const Duration(milliseconds: 450));
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pumpAndSettle();
}

/// Coche des valeurs dans la dernière condition, puis ferme le menu.
Future<void> _cocher(WidgetTester tester, List<String> valeurs) async {
  final champ = find.text('Est l’un de').last;
  await _appuyer(tester, champ);
  for (final valeur in valeurs) {
    await _appuyer(tester, find.widgetWithText(CheckboxMenuButton, valeur));
  }
  await tester.tapAt(const Offset(5, 5));
  await tester.pumpAndSettle();
}

void main() {
  group('Règles', () {
    const mineGoma = Contact(
      id: '1',
      email: 'a@test.example',
      nom: 'A',
      secteur: 'Mines',
      ville: 'Goma',
      poste: 'Responsable sécurité',
    );

    test('ET, OU et SAUF se combinent', () {
      final mines = _secteur('Mines');
      final likasi = _ville(['Likasi']);
      bool groupe(Liaison liaison, List<Regle> regles) =>
          correspond(Groupe(liaison: liaison, regles: regles), mineGoma);

      expect(groupe(Liaison.toutes, [mines, likasi]), isFalse);
      expect(groupe(Liaison.auMoinsUne, [mines, likasi]), isTrue);
      expect(groupe(Liaison.aucune, [mines, likasi]), isFalse);
      expect(groupe(Liaison.aucune, [likasi]), isTrue);
      expect(
        groupe(Liaison.toutes, [
          mines,
          Groupe(liaison: Liaison.aucune, regles: [likasi]),
        ]),
        isTrue,
      );
    });

    test('Un champ libre cherche un morceau, sans accents', () {
      expect(
        correspond(
          Condition(champ: ChampSegment.poste, valeurs: const ['SECURITE']),
          mineGoma,
        ),
        isTrue,
      );
    });

    test('Le résumé met des parenthèses quand il le faut', () {
      final l10n = AppLocalizationsFr();
      final alternative = Groupe(
        liaison: Liaison.auMoinsUne,
        regles: [
          _ville(['Goma', 'Likasi']),
          _secteur('ONG'),
        ],
      );
      expect(
        resumer(Groupe(regles: [_secteur('Mines'), alternative]), l10n),
        'Secteur : Mines et (Ville : Goma ou Likasi ou Secteur : ONG)',
      );
      final exclusion = alternative.avec(liaison: Liaison.aucune);
      expect(
        resumer(Groupe(regles: [exclusion, _secteur('Mines')]), l10n),
        'Secteur : Mines, sauf (Ville : Goma ou Likasi ou Secteur : ONG)',
      );
      expect(
        resumer(
          Groupe(liaison: Liaison.aucune, regles: [_secteur('ONG')]),
          l10n,
        ),
        'tous les contacts sauf Secteur : ONG',
      );
    });
  });

  testWidgets('Créer un segment avec une exclusion, sur téléphone', (
    tester,
  ) async {
    await _ouvrir(tester, const Size(360, 640));
    await _appuyer(tester, find.text('Créer'));

    // Rien n’est rempli : le nom et la valeur manquent.
    await _appuyer(tester, find.text('Enregistrer'));
    expect(find.text('Donnez un nom à ce segment.'), findsOneWidget);
    expect(find.text('Choisissez au moins une valeur.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Mines hors Goma');
    await _cocher(tester, ['Mines']);
    expect(find.text('9 contacts joignables sur 11'), findsOneWidget);

    await _appuyer(tester, find.text('Groupe'));
    expect(
      find.text('Complétez les conditions pour voir l’audience.'),
      findsOneWidget,
    );
    await _appuyer(tester, find.text('OU : au moins une condition'));
    await tester.tap(find.text('SAUF : aucune condition').last);
    await tester.pumpAndSettle();
    await _appuyer(tester, find.text('Secteur').last);
    await tester.tap(find.text('Ville').last);
    await tester.pumpAndSettle();
    await _cocher(tester, ['Goma', 'Likasi']);

    await _appuyer(tester, find.text('Enregistrer'));
    expect(find.text('Segment enregistré.'), findsOneWidget);
    expect(find.text('Mines hors Goma'), findsOneWidget);
    expect(
      find.text('Secteur : Mines, sauf Ville : Goma ou Likasi'),
      findsOneWidget,
    );
  });

  testWidgets('Modifier un segment, et retirer une condition', (tester) async {
    await _ouvrir(tester, const Size(1280, 900));
    await _appuyer(tester, find.text('Entreprises minières du Katanga'));
    await _appuyer(tester, find.byTooltip('Retirer la condition').last);
    expect(find.text('9 contacts joignables sur 11'), findsOneWidget);

    // Quitter sans enregistrer demande confirmation.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abandonner'));
    await tester.pumpAndSettle();
    expect(find.byType(SegmentFormPage), findsNothing);
    expect(find.textContaining('Kolwezi'), findsOneWidget);
  });

  testWidgets('Supprimer un segment', (tester) async {
    await _ouvrir(tester, const Size(1280, 900));
    await _appuyer(tester, find.text('Entreprises minières du Katanga'));
    await _appuyer(tester, find.byTooltip('Supprimer'));
    await _appuyer(tester, find.widgetWithText(FilledButton, 'Supprimer'));
    expect(find.text('Segment supprimé.'), findsOneWidget);
    expect(find.text('Entreprises minières du Katanga'), findsNothing);
  });

  testWidgets('L’audience suit la suppression d’un contact', (tester) async {
    await _ouvrir(tester, const Size(1280, 900));
    String audience() => tester
        .widgetList<Text>(find.textContaining('joignables sur'))
        .first
        .data!;
    final avant = audience();

    // Aline Banza : Mines, Lubumbashi.
    await _appuyer(tester, find.text('Contacts'));
    await _appuyer(tester, find.text('Aline Banza'));
    await _appuyer(tester, find.byTooltip('Supprimer'));
    await _appuyer(tester, find.widgetWithText(FilledButton, 'Supprimer'));
    await _appuyer(tester, find.text('Segments'));
    expect(audience(), isNot(avant));
  });
}
