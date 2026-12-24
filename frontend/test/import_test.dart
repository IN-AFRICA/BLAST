import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blast/features/contacts/import/choix_fichier.dart';
import 'package:blast/features/contacts/import/import_contacts.dart';
import 'package:blast/features/contacts/import/lecture_fichier.dart';

import 'lancer.dart';

Uint8List _utf8(String texte) => utf8.encode(texte);

/// Classeur minimal, avec les particularités d’Excel : textes partagés, cellule
/// vide absente, feuille dont le nom ne suit pas l’ordre des onglets.
Uint8List _xlsx() {
  final archive = Archive();
  void ajouter(String nom, String contenu) =>
      archive.addFile(ArchiveFile.bytes(nom, utf8.encode(contenu)));
  const ns =
      'xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"';
  ajouter(
    'xl/workbook.xml',
    '<workbook $ns xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
        '<sheets><sheet name="Contacts" sheetId="2" r:id="rId7"/>'
        '<sheet name="Autre" sheetId="1" r:id="rId1"/></sheets></workbook>',
  );
  ajouter(
    'xl/_rels/workbook.xml.rels',
    '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Target="worksheets/sheet1.xml"/>'
        '<Relationship Id="rId7" Target="worksheets/sheet2.xml"/></Relationships>',
  );
  ajouter(
    'xl/worksheets/sheet1.xml',
    '<worksheet $ns><sheetData/></worksheet>',
  );
  ajouter(
    'xl/sharedStrings.xml',
    '<sst $ns><si><t>Nom</t></si><si><t>E-mail</t></si>'
        '<si><r><t>Zoé </t></r><r><t>Test</t></r></si></sst>',
  );
  ajouter(
    'xl/worksheets/sheet2.xml',
    '<worksheet $ns><sheetData>'
        '<row r="1"><c r="A1" t="s"><v>0</v></c><c r="C1" t="s"><v>1</v></c></row>'
        '<row r="4"><c r="A4" t="s"><v>2</v></c><c r="B4"><v>12</v></c>'
        '<c r="C4" t="inlineStr"><is><t>zoe@test.example</t></is></c></row>'
        '</sheetData></worksheet>',
  );
  return ZipEncoder().encodeBytes(archive);
}

Matcher _refuse(ErreurFichier erreur) =>
    throwsA(isA<FichierRefuse>().having((r) => r.erreur, 'erreur', erreur));

void main() {
  group('Lecture', () {
    test('CSV avec guillemets, séparateur et retour dans une cellule', () {
      final tableau = lireFichier(
        _utf8(
          'Nom;E-mail\r\n"Dupont; ""Jo""\nfils";a@b.example\r\n\r\nLu;c@d.example',
        ),
      );
      expect(tableau.entetes, ['Nom', 'E-mail']);
      expect(tableau.lignes, hasLength(2));
      expect(tableau.lignes[0].cellules[0], 'Dupont; "Jo"\nfils');
      // La ligne vide est sautée, mais compte dans la numérotation.
      expect(tableau.lignes[1].numero, 4);
    });

    test('CSV d’Excel en Windows-1252, et UTF-8 avec marque d’ordre', () {
      final ancien = Uint8List.fromList([
        ...ascii.encode('email,nom\na@b.example,H'),
        0xE9, 0x6C, 0x92, 0x9C, //
      ]);
      expect(lireFichier(ancien).lignes.single.cellules[1], 'Hél’œ');

      final marque = Uint8List.fromList([
        0xEF, 0xBB, 0xBF, //
        ..._utf8('email,nom\na@b.example,Hélène'),
      ]);
      expect(lireFichier(marque).entetes.first, 'email');
      expect(lireFichier(marque).lignes.single.cellules[1], 'Hélène');
    });

    test('Un fichier sans titres garde sa première ligne', () {
      final tableau = lireFichier(_utf8('Ana,a@b.example\nBo,c@d.example'));
      expect(tableau.entetes, ['', '']);
      expect(tableau.lignes, hasLength(2));
      expect(devinerCorrespondance(tableau), {ChampImport.email: 1});
    });

    test(
      'Classeur Excel : bonne feuille, cellules vides, numéros de ligne',
      () {
        final tableau = lireFichier(_xlsx());
        expect(tableau.entetes, ['Nom', '', 'E-mail']);
        expect(tableau.lignes.single.numero, 4);
        expect(tableau.lignes.single.cellules, [
          'Zoé Test',
          '12',
          'zoe@test.example',
        ]);
      },
    );

    test('Les fichiers inutilisables sont refusés avec la bonne raison', () {
      expect(() => lireFichier(Uint8List(0)), _refuse(ErreurFichier.vide));
      expect(
        () => lireFichier(_utf8('nom,email\n')),
        _refuse(ErreurFichier.vide),
      );
      expect(
        () => lireFichier(_utf8('%PDF-1.7 texte')),
        _refuse(ErreurFichier.illisible),
      );
      expect(
        () => lireFichier(Uint8List.fromList([0x50, 0x4B, 3, 4, 9, 9])),
        _refuse(ErreurFichier.illisible),
      );
      expect(
        () => lireFichier(Uint8List.fromList([0xD0, 0xCF, 0x11, 0xE0])),
        _refuse(ErreurFichier.ancienExcel),
      );
      expect(
        () => lireFichier(Uint8List(tailleMaxFichier + 1)),
        _refuse(ErreurFichier.tropGros),
      );
      expect(
        () => lireFichier(_utf8('email\n${'a@b.example\n' * 20001}')),
        _refuse(ErreurFichier.tropDeLignes),
      );
    });

    test('Les titres courants sont reconnus', () {
      final tableau = lireFichier(
        _utf8('Prénom;NOM;Adresse e-mail;Société;Ville\n;;a@b.example;;'),
      );
      expect(devinerCorrespondance(tableau), {
        ChampImport.prenom: 0,
        ChampImport.nom: 1,
        ChampImport.email: 2,
        ChampImport.entreprise: 3,
        ChampImport.ville: 4,
      });
    });
  });

  const csv =
      'Prénom;Nom;E-mail;Ville\n'
      'Zoé;Essai;ZOE@test.example;Likasi\n'
      'Zoé;Essai;zoe@test.example;Likasi\n'
      'Max;;pas une adresse;\n'
      'Léa;Vide;;\n'
      'Aline;Banza;aline.banza@minesduplateau.example;\n'
      ';;sansnom@test.example;\n';

  Future<void> ouvrir(WidgetTester tester, String contenu, Size ecran) async {
    await lancer(
      tester,
      enregistre: {'langue': 'fr'},
      ecran: ecran,
      remplacements: [
        choisirFichierProvider.overrideWithValue(
          () async => (nom: 'liste.csv', octets: _utf8(contenu)),
        ),
      ],
    );
    await tester.tap(find.text('Contacts'));
    await tester.pumpAndSettle();
    await tester.tap(
      ecran.width < 768 ? find.byTooltip('Importer') : find.text('Importer'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Choisir un fichier'));
    await tester.pumpAndSettle();
  }

  Future<void> appuyer(WidgetTester tester, String bouton) async {
    final cible = find.widgetWithText(FilledButton, bouton);
    await tester.ensureVisible(cible);
    await tester.pumpAndSettle();
    await tester.tap(cible);
    await tester.pumpAndSettle();
  }

  testWidgets('Import complet sur téléphone, sans consentement', (
    tester,
  ) async {
    await ouvrir(tester, csv, const Size(360, 640));
    expect(find.text('liste.csv : 6 lignes'), findsOneWidget);
    await appuyer(tester, 'Continuer');
    await appuyer(tester, 'Vérifier');

    expect(find.text('En double dans le fichier'), findsOneWidget);
    expect(
      find.text('Ligne 4, pas une adresse : Adresse non valide'),
      findsOneWidget,
    );
    expect(find.text('Ligne 5 : Adresse manquante'), findsOneWidget);
    expect(find.text('Déjà dans Blast, laissé tel quel'), findsOneWidget);

    await appuyer(tester, 'Importer 2 contacts');
    expect(find.text('2 contacts importés'), findsOneWidget);

    await appuyer(tester, 'Voir les contacts');
    expect(find.text('66 contacts'), findsOneWidget);
    // Sans nom, l’adresse sert de nom.
    expect(find.text('sansnom@test.example'), findsNWidgets(2));

    await tester.tap(find.text('Zoé Essai'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('aucun consentement enregistré'),
      findsOneWidget,
    );
  });

  testWidgets('La preuve du consentement est exigée puis enregistrée', (
    tester,
  ) async {
    await ouvrir(tester, csv, const Size(1280, 900));
    await appuyer(tester, 'Continuer');
    await tester.tap(find.text('Oui, et je peux le prouver'));
    await tester.pumpAndSettle();
    await appuyer(tester, 'Vérifier');
    expect(find.text('Cette information est obligatoire.'), findsNWidgets(3));

    await tester.tap(find.text('Date du consentement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Salon');
    await tester.enterText(find.byType(TextFormField).last, 'J’accepte.');
    await appuyer(tester, 'Vérifier');
    await appuyer(tester, 'Importer 2 contacts');
    await appuyer(tester, 'Voir les contacts');
    await tester.tap(find.text('Zoé Essai'));
    await tester.pumpAndSettle();
    expect(find.text('J’accepte.'), findsOneWidget);
    expect(find.textContaining('pas encore confirmée'), findsOneWidget);
    expect(find.text('La demande va partir'), findsOneWidget);
  });

  testWidgets('Importer sans demander de confirmation', (tester) async {
    await ouvrir(tester, csv, const Size(360, 720));
    await appuyer(tester, 'Continuer');
    Future<void> toucher(String texte) async {
      await tester.ensureVisible(find.text(texte));
      await tester.pumpAndSettle();
      await tester.tap(find.text(texte));
      await tester.pumpAndSettle();
    }

    await toucher('Exception : client existant');
    expect(find.text('Demander une confirmation par e-mail'), findsNothing);
    await toucher('Oui, et je peux le prouver');
    const detail = 'Chaque personne devra confirmer par e-mail.';
    expect(find.text(detail), findsOneWidget);
    await toucher('Demander une confirmation par e-mail');
    expect(find.text(detail), findsNothing);

    await toucher('Date du consentement');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Salon');
    await tester.enterText(find.byType(TextFormField).last, 'J’accepte.');
    await appuyer(tester, 'Vérifier');
    await appuyer(tester, 'Importer 2 contacts');
    await appuyer(tester, 'Voir les contacts');
    await tester.tap(find.text('Zoé Essai'));
    await tester.pumpAndSettle();
    expect(find.text('Non demandée'), findsOneWidget);
    expect(find.textContaining('Ne recevra aucune campagne'), findsNothing);
  });

  testWidgets('Sans colonne d’adresses, on ne peut pas continuer', (
    tester,
  ) async {
    await ouvrir(tester, 'nom,ville\nAna,Goma', const Size(1280, 900));
    expect(find.text('Choisissez la colonne des adresses.'), findsOneWidget);
    final continuer = find.widgetWithText(FilledButton, 'Continuer');
    expect(tester.widget<FilledButton>(continuer).onPressed, isNull);
  });

  testWidgets('Un fichier refusé affiche la raison', (tester) async {
    await ouvrir(tester, '%PDF-1.7', const Size(360, 640));
    expect(find.textContaining('n’a pas pu être lu'), findsOneWidget);
  });
}
