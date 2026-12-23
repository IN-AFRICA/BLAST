import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:blast/core/auth/role.dart';
import 'package:blast/core/fichiers.dart';
import 'package:blast/core/navigation/coquille.dart';

import 'lancer.dart';

const _fr = {'langue': 'fr'};

Future<GoRouter> _ouvrir(
  WidgetTester tester,
  String adresse, {
  Future<FichierChoisi?> Function(GenreFichier)? choisir,
  Role role = Role.administrateur,
}) async {
  await lancer(
    tester,
    enregistre: _fr,
    ecran: const Size(360, 720),
    role: role,
    remplacements: [
      if (choisir != null) selecteurFichierProvider.overrideWithValue(choisir),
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

void main() {
  testWidgets('Ajouter un document, puis le supprimer', (tester) async {
    final fichiers = <FichierChoisi?>[
      (nom: 'macro.exe', octets: Uint8List(8)),
      (nom: 'Contrat 2027.pdf', octets: Uint8List(2048)),
    ];
    final router = await _ouvrir(
      tester,
      '/documents',
      choisir: (_) async => fichiers.removeAt(0),
    );
    await _appuyer(tester, find.text('Ajouter'));
    final valider = find.widgetWithText(FilledButton, 'Ajouter').last;
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nom du document'),
      'Contrat',
    );
    await _appuyer(tester, valider);
    expect(find.text('Choisissez un fichier.'), findsOneWidget);

    await _appuyer(tester, find.text('Choisir un fichier'));
    await _appuyer(tester, valider);
    expect(find.textContaining('n’est pas accepté'), findsOneWidget);
    await _appuyer(tester, find.text('macro.exe'));
    await _appuyer(tester, valider);

    expect(router.state.uri.path, '/documents/2');
    expect(find.text('Contrat'), findsOneWidget);
    expect(find.text('2 Ko'), findsOneWidget);
    expect(find.text('Sans limite'), findsOneWidget);

    await _appuyer(tester, find.byTooltip('Supprimer'));
    await _appuyer(tester, find.widgetWithText(FilledButton, 'Supprimer'));
    expect(router.state.uri.path, '/documents');
    expect(find.text('Contrat'), findsNothing);
  });

  testWidgets('Un fichier trop lourd est refusé avant l’envoi', (tester) async {
    await _ouvrir(
      tester,
      '/documents',
      choisir: (_) async => throw const FichierTropGros(),
    );
    await _appuyer(tester, find.text('Ajouter'));
    await _appuyer(tester, find.text('Choisir un fichier'));
    expect(find.text('Ce fichier dépasse 10 Mo.'), findsOneWidget);
  });

  testWidgets('La fiche montre les lecteurs et copie le lien', (tester) async {
    String? copie;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (appel) async {
        if (appel.method == 'Clipboard.setData') {
          copie = (appel.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await _ouvrir(tester, '/documents/1');
    expect(find.text('Ouvert par 2 personnes sur 21'), findsOneWidget);
    expect(find.text('Grâce Mbuyi'), findsOneWidget);
    await _appuyer(tester, find.text('Copier le lien'));
    expect(copie, 'https://blast.example/portail/d/ref-1');
  });

  testWidgets('Un analyste n’ouvre pas les documents', (tester) async {
    final router = await _ouvrir(tester, '/documents', role: Role.analyste);
    expect(router.state.uri.path, '/');
  });
}
