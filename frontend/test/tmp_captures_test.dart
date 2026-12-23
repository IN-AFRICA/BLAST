import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'lancer.dart';

const out = String.fromEnvironment('OUT');
const icons = String.fromEnvironment('ICONS');
const l = int.fromEnvironment('L', defaultValue: 384);
Future<void> police(String f, List<String> p) async {
  final c = FontLoader(f);
  for (final x in p) {
    c.addFont(Future.value(ByteData.sublistView(File(x).readAsBytesSync())));
  }
  await c.load();
}

void main() {
  setUpAll(() async {
    await police('Inter', [
      for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold'])
        'assets/fonts/Inter-$w.ttf',
    ]);
    await police('Lexend', [
      for (final w in ['Medium', 'SemiBold', 'Bold'])
        'assets/fonts/Lexend-$w.ttf',
    ]);
    await police('MaterialIcons', [icons]);
  });
  Future<void> photo(String n) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile(Uri.file('$out/$n.png', windows: true)),
  );
  void ecran(
    String nom,
    String chemin, {
    double h = 800,
    Future<void> Function(WidgetTester)? puis,
    bool connecte = true,
  }) {
    testWidgets(nom, (tester) async {
      await lancer(
        tester,
        enregistre: {'langue': 'fr'},
        ecran: Size(l.toDouble(), h),
        connecte: connecte,
      );
      if (chemin != '/') {
        GoRouter.of(tester.element(find.byType(Scaffold).last)).go(chemin);
        await attendre(tester);
      }
      if (puis != null) {
        await puis(tester);
        await attendre(tester);
      }
      await photo(nom);
    });
  }

  Future<void> Function(WidgetTester) t(String s) => (tester) async {
    final f = find.text(s).last;
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  };
  ecran('01_accueil', '/', h: 1300);
  ecran('02_plus', '/', puis: t('Plus'));
  ecran('03_connexion', '/', connecte: false);
  ecran('04_contacts', '/contacts');
  ecran('05_fiche', '/contacts/1', h: 1300);
  ecran('06_contact_form', '/contacts/nouveau', h: 1900);
  ecran('07_import', '/contacts/import');
  ecran('08_bloquees', '/contacts/bloquees');
  ecran('09_segments', '/segments');
  ecran('10_segment', '/segments/1');
  ecran('11_modeles', '/modeles');
  ecran('12_modele', '/modeles/1', h: 1000);
  ecran('13_modele_apercu', '/modeles/1', puis: t('Aperçu'));
  ecran('14_campagnes', '/campagnes');
  for (final i in [1, 2, 3, 4, 5]) {
    ecran('15_campagne$i', '/campagnes/$i', h: 1300);
  }
  ecran('16_campagne_form', '/campagnes/nouvelle');
  ecran('17_stats', '/statistiques', h: 1500);
  ecran('18_admin', '/administration');
  ecran('19_domaines', '/administration', h: 1300, puis: t('Domaines d’envoi'));
  ecran('20_journal', '/administration', puis: t('Journal d’audit'));
  ecran('21_inviter', '/administration', puis: t('Inviter'));
  ecran('22_parametres', '/parametres', h: 900);
}
