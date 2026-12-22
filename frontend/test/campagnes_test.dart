import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blast/features/administration/journal.dart';
import 'package:blast/features/campagnes/campagne.dart';
import 'package:blast/features/campagnes/campagnes_fictives.dart';
import 'package:blast/features/contacts/contact.dart';
import 'package:blast/features/contacts/contacts_fictifs.dart';
import 'package:blast/features/contacts/contacts_repository.dart';
import 'package:blast/features/modeles/modele.dart';
import 'package:blast/features/modeles/modeles_fictifs.dart';
import 'package:blast/features/segments/segments_fictifs.dart';
import 'package:blast/features/segments/segments_repository.dart';

import 'lancer.dart';

class _Depots {
  final contacts = ContactsFictifs();
  final modeles = ModelesFictifs();
  late final segments = SegmentsFictifs(contacts);
  final journal = JournalFictif(() => 'test@example.com');
  late final campagnes = CampagnesFictives(
    contacts,
    segments,
    modeles,
    journal,
  );

  /// Un brouillon pour tous les contacts.
  Future<Campagne> brouillon({int parLot = 500}) => campagnes.enregistrer(
    Campagne(id: '', nom: 'Essai', modeleId: '1', parLot: parLot),
  );

  Future<Campagne> lire(String id) async =>
      (await campagnes.trouver(id)) ?? fail('Campagne absente');
}

Future<void> _ouvrir(WidgetTester tester, {String? campagne}) async {
  await lancer(
    tester,
    enregistre: {'langue': 'fr'},
    ecran: const Size(1280, 900),
  );
  await tester.tap(find.text('Campagnes'));
  await tester.pumpAndSettle();
  if (campagne != null) {
    await tester.tap(find.text(campagne));
    await tester.pumpAndSettle();
  }
}

void main() {
  test('L’envoi avance par lots et ne traite personne deux fois', () async {
    final depots = _Depots();
    final attendus = depots.contacts.tous.where((c) => c.joignable).length;
    final id = (await depots.brouillon()).id;
    await depots.campagnes.lancer(id);

    var campagne = await depots.lire(id);
    expect(campagne.etat, EtatCampagne.enCours);
    expect(campagne.bilan.destinataires, attendus);
    expect(campagne.bilan.traites, 10);

    while (campagne.etat == EtatCampagne.enCours) {
      campagne = await depots.lire(id);
    }
    expect(campagne.etat, EtatCampagne.terminee);
    expect(campagne.bilan.traites, attendus);

    final ids = <String>{};
    for (var page = 0; page * 25 < attendus; page++) {
      final liste = await depots.campagnes.destinataires(id, page: page);
      ids.addAll(liste.envois.map((e) => e.contactId));
    }
    expect(ids, hasLength(attendus));

    // Les adresses en échec ou désabonnées ne servent plus.
    expect(
      depots.contacts.tous.where((c) => c.joignable).length,
      attendus - campagne.bilan.rebonds - campagne.bilan.desabonnes,
    );
    expect(campagne.bilan.rebonds, greaterThan(0));
  });

  test(
    'Une pause arrête les lots ; un désabonnement compte à la reprise',
    () async {
      final depots = _Depots();
      final id = (await depots.brouillon()).id;
      await depots.campagnes.lancer(id);
      await depots.lire(id);
      await depots.campagnes.suspendre(id);
      expect((await depots.lire(id)).bilan.traites, 10);
      expect((await depots.lire(id)).bilan.traites, 10);

      final attente = await depots.campagnes.destinataires(
        id,
        etat: EtatEnvoi.enAttente,
      );
      final refus = attente.envois.first;
      await depots.contacts.desabonner(refus.contactId);
      await depots.campagnes.reprendre(id);
      expect((await depots.lire(id)).bilan.ignores, 1);

      await depots.campagnes.annuler(id);
      final arretee = await depots.lire(id);
      expect(arretee.etat, EtatCampagne.annulee);
      expect(arretee.bilan.traites, 20);
      expect(depots.campagnes.reprendre(id), throwsException);
    },
  );

  test(
    'Une campagne programmée garde son message, puis part à l’heure',
    () async {
      final depots = _Depots();
      final id = (await depots.brouillon()).id;
      await depots.campagnes.lancer(
        id,
        quand: DateTime.now().add(const Duration(milliseconds: 1500)),
      );
      await depots.modeles.enregistrer(
        const Modele(id: '1', nom: 'Changé', objet: 'Changé', html: '<p>x</p>'),
      );
      final programmee = await depots.lire(id);
      expect(programmee.etat, EtatCampagne.programmee);
      expect(programmee.message!.objet, isNot('Changé'));

      await Future<void>.delayed(const Duration(milliseconds: 1000));
      expect((await depots.lire(id)).etat, EtatCampagne.enCours);
    },
  );

  test('Modifier le modèle rend le test périmé', () async {
    final depots = _Depots();
    final id = (await depots.brouillon()).id;
    expect((await depots.lire(id)).testee, isFalse);
    await depots.campagnes.envoyerTest(id, ['test@example.com']);
    expect((await depots.lire(id)).testee, isTrue);

    await depots.modeles.enregistrer(
      const Modele(id: '1', nom: 'M', objet: 'O', html: '<p>x</p>'),
    );
    expect((await depots.lire(id)).testee, isFalse);

    await depots.modeles.supprimer('1');
    expect((await depots.lire(id)).prete, isFalse);
    expect(depots.campagnes.lancer(id), throwsException);
  });

  testWidgets('Créer une campagne, la tester, la lancer et la suivre', (
    tester,
  ) async {
    await _ouvrir(tester);
    await tester.tap(find.text('Créer'));
    await attendre(tester);

    await tester.tap(find.text('Enregistrer'));
    await attendre(tester);
    expect(find.text('Cette information est obligatoire.'), findsNWidgets(3));

    await tester.enterText(find.byType(TextFormField).first, 'Ma campagne');
    for (final (champ, choix) in [
      ('Modèle', 'Invitation à une formation'),
      ('Destinataires', 'Tous les contacts'),
    ]) {
      await tester.tap(find.text(champ));
      await attendre(tester);
      await tester.tap(find.text(choix).last);
      await attendre(tester);
    }
    await tester.tap(find.text('Enregistrer'));
    await attendre(tester);
    expect(find.text('Brouillon'), findsOneWidget);

    // Sans test, le lancement prévient.
    await tester.tap(find.text('Lancer'));
    await attendre(tester);
    expect(find.textContaining('Aucun test n’a été envoyé'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await attendre(tester);

    await tester.tap(find.text('Envoyer un test'));
    await attendre(tester);
    await tester.enterText(find.byType(TextField).last, 'pas une adresse');
    await tester.tap(find.text('Envoyer'));
    await attendre(tester);
    expect(find.text('Cette adresse n’est pas valide.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'test@example.com');
    await tester.tap(find.text('Envoyer'));
    await attendre(tester);
    expect(find.text('Dernier test'), findsOneWidget);

    await tester.tap(find.text('Lancer'));
    await attendre(tester);
    expect(find.textContaining('Aucun test n’a été envoyé'), findsNothing);
    await tester.tap(find.text('Lancer').last);
    await attendre(tester);
    expect(find.text('En cours'), findsOneWidget);
    expect(find.textContaining('10 sur '), findsOneWidget);

    // La page avance toute seule.
    await tester.pump(const Duration(seconds: 3));
    await attendre(tester);
    expect(find.textContaining('20 sur '), findsOneWidget);

    await tester.tap(find.text('Mettre en pause'));
    await attendre(tester);
    expect(find.text('En pause'), findsOneWidget);
    await tester.tap(find.text('Arrêter l’envoi'));
    await attendre(tester);
    await tester.tap(find.text('Arrêter l’envoi').last);
    await attendre(tester);
    expect(find.text('Arrêtée'), findsOneWidget);
    await attendre(tester);
  });

  testWidgets('Une date passée ne se programme pas', (tester) async {
    await _ouvrir(tester, campagne: 'Formation pour les mines');
    await tester.tap(find.text('Lancer'));
    await attendre(tester);
    await tester.tap(find.text('Plus tard'));
    await attendre(tester);
    await tester.tap(find.text('Programmer'));
    await attendre(tester);
    expect(find.text('Choisissez une date à venir.'), findsOneWidget);
  });

  testWidgets('Une campagne terminée montre ses destinataires', (tester) async {
    await _ouvrir(tester, campagne: 'Lettre d’information n° 3');
    expect(find.text('Terminée'), findsOneWidget);
    expect(find.byTooltip('Supprimer'), findsNothing);
    await tester.ensureVisible(find.byTooltip('État'));
    await attendre(tester);
    await tester.tap(find.byTooltip('État'));
    await attendre(tester);
    await tester.tap(find.widgetWithText(MenuItemButton, 'Annulé'));
    await attendre(tester);
    expect(find.text('Aucun destinataire dans cet état.'), findsOneWidget);
  });

  testWidgets('Le lancement annonce le nombre de contacts du moment', (
    tester,
  ) async {
    await _ouvrir(tester, campagne: 'Formation pour les mines');
    expect(find.text('6 contacts joignables sur 7'), findsOneWidget);

    // Un contact du segment se désabonne pendant que la page est ouverte.
    final ref = ProviderScope.containerOf(tester.element(find.text('Lancer')));
    final contacts = ref.read(contactsFictifsProvider);
    final regles = ref.read(segmentsFictifsProvider).parId('1')!.regles;
    contacts.signaler(
      contacts.tous.firstWhere((c) => c.joignable && correspond(regles, c)).id,
      StatutContact.desabonne,
    );
    await tester.tap(find.text('Lancer'));
    await attendre(tester);
    expect(find.textContaining('5 contacts recevront'), findsOneWidget);
  });
}
