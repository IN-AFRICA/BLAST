import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blast/core/theme/tokens.dart';
import 'package:blast/core/ui/pagination.dart';
import 'package:go_router/go_router.dart';

import 'package:blast/features/contacts/contact.dart';
import 'package:blast/features/contacts/contact_page.dart';
import 'package:blast/features/contacts/contacts_page.dart';

import 'fictifs/contacts_fictifs.dart';
import 'lancer.dart';

Future<void> _ouvrir(
  WidgetTester tester, {
  Size ecran = const Size(1280, 800),
}) async {
  await lancer(tester, enregistre: {'langue': 'fr'}, ecran: ecran);
  await tester.tap(find.text('Contacts'));
  await tester.pumpAndSettle();
}

Future<void> _chercher(WidgetTester tester, String texte) async {
  await tester.enterText(find.byType(SearchBar), texte);
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pumpAndSettle();
}

void main() {
  test(
    'Les adresses fictives sont uniques et sur un domaine réservé',
    () async {
      final depot = ContactsFictifs();
      final emails = <String>[
        for (var page = 0; page < 3; page++)
          for (final c in (await depot.chercher(
            FiltreContacts(page: page),
          )).contacts)
            c.email,
      ];
      expect(emails, hasLength(64));
      expect(emails.toSet(), hasLength(64));
      expect(emails.every((e) => e.endsWith('.example')), isTrue);
    },
  );

  testWidgets('La recherche ignore les accents et peut être effacée', (
    tester,
  ) async {
    await _ouvrir(tester);
    expect(find.text('64 contacts'), findsOneWidget);

    await _chercher(tester, 'helene');
    expect(find.text('4 contacts'), findsOneWidget);
    expect(find.textContaining('Hélène'), findsNWidgets(4));

    await _chercher(tester, 'zzz');
    expect(find.text('Aucun résultat'), findsOneWidget);
    await tester.tap(find.text('Effacer les filtres').last);
    await tester.pumpAndSettle();
    expect(find.text('64 contacts'), findsOneWidget);
    expect(find.text('zzz'), findsNothing);
  });

  testWidgets('Un filtre se choisit dans son menu et se retire', (
    tester,
  ) async {
    await _ouvrir(tester);
    await tester.tap(find.widgetWithText(FilterChip, 'Statut'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'Plainte'));
    await tester.pumpAndSettle();
    expect(find.text('4 contacts'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Plainte'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'Tout afficher'));
    await tester.pumpAndSettle();
    expect(find.text('64 contacts'), findsOneWidget);
  });

  testWidgets('La pagination va jusqu’à la dernière page', (tester) async {
    await _ouvrir(tester);
    for (final plage in ['1 à 25 sur 64', '26 à 50 sur 64', '51 à 64 sur 64']) {
      await tester.scrollUntilVisible(
        find.text(plage),
        400,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      final suivante = find.widgetWithIcon(IconButton, Icons.chevron_right);
      if (plage.startsWith('51')) {
        expect(tester.widget<IconButton>(suivante).onPressed, isNull);
      } else {
        await tester.tap(suivante);
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('La bordure du bas devient celle de la pagination', (
    tester,
  ) async {
    await lancer(
      tester,
      ecran: const Size(360, 640),
      enregistre: {'langue': 'fr'},
    );
    await tester.tap(find.text('Contacts'));
    await attendre(tester);

    bool bordureVisible() {
      final boite = tester.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.byType(NavigationBar),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final bord = (boite.decoration as BoxDecoration).border! as Border;
      return bord.top.color.a > 0;
    }

    final liste = tester.state<ScrollableState>(
      find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    final haut = tester.getTopLeft(find.byType(NavigationBar)).dy;
    expect(bordureVisible(), isTrue);

    liste.position.jumpTo(liste.position.maxScrollExtent);
    await tester.pumpAndSettle();
    liste.position.jumpTo(liste.position.maxScrollExtent);
    await tester.pumpAndSettle();
    final fin = liste.position.maxScrollExtent;
    expect(bordureVisible(), isFalse);

    // Pixel par pixel, il y a toujours une bordure et une seule.
    for (var reste = 80.0; reste >= 0; reste--) {
      liste.position.jumpTo(fin - reste);
      await tester.pump();
      final pagination = find.byType(Pagination, skipOffstage: false);
      final trait = tester.getTopLeft(pagination).dy - traitFin;
      expect(bordureVisible(), trait >= haut, reason: 'reste $reste');
    }

    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();
    expect(bordureVisible(), isTrue);
  });

  testWidgets('La fiche dit pourquoi un contact ne recevra rien', (
    tester,
  ) async {
    await _ouvrir(tester, ecran: const Size(360, 640));
    // Le quatrième contact n’a pas de consentement.
    await tester.tap(find.text('David Kalala'));
    await tester.pumpAndSettle();
    expect(find.byType(ContactPage), findsOneWidget);
    expect(
      find.textContaining('aucun consentement enregistré'),
      findsOneWidget,
    );

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(ContactPage), findsNothing);
    expect(find.text('64 contacts'), findsOneWidget);
  });

  testWidgets('Une adresse inconnue affiche « Contact introuvable »', (
    tester,
  ) async {
    await _ouvrir(tester);
    GoRouter.of(tester.element(find.byType(ContactsPage))).go('/contacts/999');
    await tester.pumpAndSettle();
    expect(find.text('Contact introuvable'), findsOneWidget);
  });
}
