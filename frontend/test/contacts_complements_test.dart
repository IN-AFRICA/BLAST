import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:blast/core/auth/role.dart';
import 'package:blast/core/fichiers.dart';
import 'package:blast/core/navigation/coquille.dart';
import 'package:blast/features/contacts/contact.dart';

import 'fictifs/contacts_fictifs.dart';
import 'lancer.dart';

const _fr = {'langue': 'fr'};
const _bureau = Size(1280, 900);

Future<void> _contacts(WidgetTester tester) async {
  await tester.tap(find.text('Contacts'));
  await tester.pumpAndSettle();
}

void main() {
  test('Un désabonnement est définitif, même sans fiche', () async {
    final depot = ContactsFictifs();
    final joignable = depot.tous.firstWhere((c) => c.joignable);
    await depot.desabonner(joignable.id);
    final apres = (await depot.trouver(joignable.id))!;
    expect(apres.statut, StatutContact.desabonne);
    expect(apres.etatConsentement, EtatConsentement.retire);
    expect(apres.joignable, isFalse);

    await depot.bloquer('nouveau@entreprise.example');
    final ajoute = await depot.enregistrer(
      const Contact(id: '', email: 'nouveau@entreprise.example', nom: 'N'),
    );
    expect(ajoute.statut, StatutContact.desabonne);
  });

  test('Une exception se confirme aussi', () {
    Contact contact({DateTime? confirmeLe}) => Contact(
      id: '1',
      email: 'contact@entreprise.example',
      nom: '',
      consentement: Consentement(
        base: BaseLegale.adresseImpersonnelle,
        date: DateTime(2026, 12),
        canal: '',
        texte: 'Adresse publiée sur le site',
      ),
      confirmeLe: confirmeLe,
    );
    expect(contact().etatConsentement, EtatConsentement.aConfirmer);
    expect(contact().joignable, isFalse);
    final confirme = contact(confirmeLe: DateTime(2026, 12, 2));
    expect(confirme.etatConsentement, EtatConsentement.exception);
    expect(confirme.joignable, isTrue);
  });

  testWidgets('Un administrateur exporte les contacts trouvés', (tester) async {
    Uint8List? fichier;
    await lancer(
      tester,
      enregistre: _fr,
      ecran: _bureau,
      remplacements: [
        enregistrerFichierProvider.overrideWithValue((nom, octets) async {
          fichier = octets;
          return true;
        }),
      ],
    );
    await _contacts(tester);
    await tester.enterText(find.byType(SearchBar), 'helene');
    await tester.pump(const Duration(milliseconds: 350));
    await attendre(tester);
    await tester.tap(find.byTooltip('Plus'));
    await attendre(tester);
    await tester.tap(find.text('Exporter ces résultats'));
    await attendre(tester);
    expect(find.text('Contacts exportés.'), findsOneWidget);
    expect(const LineSplitter().convert(utf8.decode(fichier!)), hasLength(5));
  });

  testWidgets('Un gestionnaire n’a pas l’export', (tester) async {
    await lancer(
      tester,
      enregistre: _fr,
      ecran: _bureau,
      role: Role.gestionnaire,
      remplacements: [
        enregistrerFichierProvider.overrideWithValue((_, _) async => true),
      ],
    );
    await _contacts(tester);
    await tester.tap(find.byTooltip('Plus'));
    await attendre(tester);
    expect(find.text('Adresses bloquées'), findsOneWidget);
    expect(find.textContaining('Exporter'), findsNothing);
  });

  testWidgets('Bloquer une adresse l’ajoute à la liste', (tester) async {
    await lancer(tester, enregistre: _fr, ecran: _bureau);
    await _contacts(tester);
    await tester.tap(find.byTooltip('Plus'));
    await attendre(tester);
    await tester.tap(find.text('Adresses bloquées'));
    await attendre(tester);
    await tester.tap(find.text('Bloquer'));
    await attendre(tester);
    await tester.enterText(find.byType(TextFormField), 'Stop@exemple.example');
    await tester.tap(find.text('Bloquer').last);
    await attendre(tester);
    expect(find.text('stop@exemple.example'), findsOneWidget);
  });

  testWidgets('Enregistrer un désabonnement depuis la fiche', (tester) async {
    final joignable = ContactsFictifs().tous.firstWhere((c) => c.joignable);
    await lancer(tester, enregistre: _fr, ecran: const Size(1280, 1600));
    await _contacts(tester);
    await tester.enterText(find.byType(SearchBar), joignable.email);
    await tester.pump(const Duration(milliseconds: 350));
    await attendre(tester);
    await tester.tap(find.text(joignable.nomAffiche));
    await attendre(tester);
    await tester.ensureVisible(find.text('Enregistrer un désabonnement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer un désabonnement'));
    await attendre(tester);
    await tester.tap(find.text('Désabonner'));
    await attendre(tester);
    expect(
      find.textContaining('cette personne s’est désabonnée'),
      findsOneWidget,
    );
    expect(find.text('Enregistrer un désabonnement'), findsNothing);
  });

  testWidgets('Redemander la confirmation depuis la fiche', (tester) async {
    final depot = ContactsFictifs();
    final attente = depot.tous.firstWhere((c) => c.peutRedemander);
    expect(attente.joignable, isFalse);
    await lancer(tester, enregistre: _fr, ecran: const Size(360, 720));
    GoRouter.of(tester.element(find.byType(Coquille)))
        .go('/contacts/${attente.id}');
    await attendre(tester);
    expect(find.text('À confirmer'), findsOneWidget);
    expect(find.textContaining('Demandée le'), findsOneWidget);
    await tester.ensureVisible(find.text('Demander la confirmation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Demander la confirmation'));
    await attendre(tester);
    expect(find.text('La demande va partir'), findsWidgets);
    expect(find.text('Demander la confirmation'), findsNothing);
    expect(find.textContaining('Demandée le'), findsNothing);
  });

  testWidgets('Accepter un contact qui n’a pas confirmé', (tester) async {
    final attente = ContactsFictifs().tous.firstWhere((c) => c.peutRedemander);
    await lancer(tester, enregistre: _fr, ecran: const Size(360, 720));
    GoRouter.of(tester.element(find.byType(Coquille)))
        .go('/contacts/${attente.id}');
    await attendre(tester);
    await tester.ensureVisible(find.text('Accepter sans confirmation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accepter sans confirmation'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Accepter'));
    await attendre(tester);
    expect(find.text('Non demandée'), findsOneWidget);
    expect(find.text('Reçu'), findsOneWidget);
    expect(find.textContaining('Ne recevra aucune campagne'), findsNothing);
    expect(find.text('Accepter sans confirmation'), findsNothing);
    expect(find.text('Demander la confirmation'), findsNothing);
  });

  testWidgets('L’historique d’un contact, de la fiche à la liste complète', (
    tester,
  ) async {
    await lancer(tester, enregistre: _fr, ecran: const Size(360, 720));
    final router = GoRouter.of(tester.element(find.byType(Coquille)));
    router.go('/contacts/1');
    await attendre(tester);
    final toutVoir = find.text('Tout voir');
    await tester.ensureVisible(toutVoir);
    await tester.pumpAndSettle();
    await tester.tap(toutVoir);
    await attendre(tester);
    expect(router.state.uri.path, '/contacts/1/historique');
    expect(find.byType(NavigationBar), findsNothing);
  });
}
