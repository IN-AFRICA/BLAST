import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/accueil/accueil_page.dart';
import '../../features/administration/administration_page.dart';
import '../../features/campagnes/campagne_form_page.dart';
import '../../features/campagnes/campagne_page.dart';
import '../../features/campagnes/campagnes_page.dart';
import '../../features/connexion/connexion_page.dart';
import '../../features/contacts/adresses_bloquees_page.dart';
import '../../features/contacts/contact_form_page.dart';
import '../../features/contacts/contact_page.dart';
import '../../features/contacts/contacts_page.dart';
import '../../features/contacts/historique_contact.dart';
import '../../features/contacts/import/import_page.dart';
import '../../features/design_system/design_system_page.dart';
import '../../features/documents/document_page.dart';
import '../../features/documents/documents_page.dart';
import '../../features/modeles/bibliotheque_page.dart';
import '../../features/modeles/modele_form_page.dart';
import '../../features/modeles/modeles_page.dart';
import '../../features/parametres/parametres_page.dart';
import '../../features/segments/segment_form_page.dart';
import '../../features/segments/segments_page.dart';
import '../../features/statistiques/statistiques_page.dart';
import '../auth/session.dart';
import '../navigation/coquille.dart';
import '../navigation/section.dart';
import '../theme/tokens.dart';
import 'routes.dart';

/// Adresse demandée avant la connexion, pour y revenir ensuite.
const _suite = 'suite';

final routerProvider = Provider<GoRouter>((ref) {
  // Le routeur est créé une fois ; il réévalue `redirect` à chaque changement
  // de session.
  final changement = ValueNotifier(0);
  ref.listen(sessionProvider, (_, _) => changement.value++);

  final router = GoRouter(
    refreshListenable: changement,
    redirect: (_, state) {
      final connecte = ref.read(sessionProvider) != null;
      final surConnexion = state.matchedLocation == Routes.connexion;
      if (!connecte && !surConnexion) {
        final demandee = state.uri.toString();
        return Uri(
          path: Routes.connexion,
          queryParameters: demandee == Routes.accueil
              ? null
              : {_suite: demandee},
        ).toString();
      }
      if (connecte && surConnexion) {
        final suite = state.uri.queryParameters[_suite];
        // Seulement une adresse interne à Blast.
        return suite != null && suite.startsWith('/') && !suite.startsWith('//')
            ? suite
            : Routes.accueil;
      }
      final section = Section.de(state.matchedLocation);
      if (section != null && !section.ouverteA(ref.read(sessionProvider))) {
        return Routes.accueil;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.connexion,
        pageBuilder: (_, state) => _enFondu(state, const ConnexionPage()),
      ),
      // Une branche par section : chacune garde son état quand on en change.
      StatefulShellRoute.indexedStack(
        pageBuilder: (_, state, shell) =>
            _enFondu(state, Coquille(shell: shell, adresse: state.uri.path)),
        branches: [
          for (final section in Section.values)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: section.route,
                  builder: (_, _) => _page(section),
                  routes: _sousPages(section),
                ),
              ],
            ),
        ],
      ),
      if (kDebugMode)
        GoRoute(
          path: Routes.designSystem,
          builder: (_, _) => const DesignSystemPage(),
        ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    changement.dispose();
  });
  return router;
});

/// Passage de la connexion à l’application, et retour.
Page<void> _enFondu(GoRouterState state, Widget child) => CustomTransitionPage(
  key: state.pageKey,
  transitionDuration: Mouvement.lent,
  transitionsBuilder: (context, arrivee, _, page) =>
      MediaQuery.disableAnimationsOf(context)
      ? page
      : FadeTransition(
          opacity: arrivee.drive(CurveTween(curve: Curves.easeOutCubic)),
          child: page,
        ),
  child: child,
);

Widget _page(Section section) => switch (section) {
  Section.accueil => const AccueilPage(),
  Section.contacts => const ContactsPage(),
  Section.segments => const SegmentsPage(),
  Section.campagnes => const CampagnesPage(),
  Section.modeles => const ModelesPage(),
  Section.documents => const DocumentsPage(),
  Section.statistiques => const StatistiquesPage(),
  Section.administration => const AdministrationPage(),
  Section.parametres => const ParametresPage(),
};

/// Écrans ouverts depuis une section, avec un retour vers elle.
List<RouteBase> _sousPages(Section section) => switch (section) {
  Section.contacts => [
    // Avant « :id », sinon « import » serait pris pour un contact.
    GoRoute(path: 'import', builder: (_, _) => const ImportPage()),
    GoRoute(path: 'nouveau', builder: (_, _) => const ContactFormPage()),
    GoRoute(path: 'bloquees', builder: (_, _) => const AdressesBloqueesPage()),
    GoRoute(
      path: ':id',
      builder: (_, state) => ContactPage(id: state.pathParameters['id']!),
      routes: [
        GoRoute(
          path: 'modifier',
          builder: (_, state) =>
              ContactFormPage(id: state.pathParameters['id']),
        ),
        GoRoute(
          path: 'historique',
          builder: (_, state) =>
              HistoriquePage(id: state.pathParameters['id']!),
        ),
      ],
    ),
  ],
  Section.segments => [
    GoRoute(path: 'nouveau', builder: (_, _) => const SegmentFormPage()),
    GoRoute(
      path: ':id',
      builder: (_, state) => SegmentFormPage(id: state.pathParameters['id']),
    ),
  ],
  Section.campagnes => [
    GoRoute(path: 'nouvelle', builder: (_, _) => const CampagneFormPage()),
    GoRoute(
      path: ':id',
      builder: (_, state) => CampagnePage(id: state.pathParameters['id']!),
      routes: [
        GoRoute(
          path: 'modifier',
          builder: (_, state) =>
              CampagneFormPage(id: state.pathParameters['id']),
        ),
      ],
    ),
  ],
  Section.modeles => [
    GoRoute(
      path: 'nouveau',
      builder: (_, _) => const BibliothequePage(),
      routes: [
        GoRoute(
          path: ':depart',
          builder: (_, state) =>
              ModeleFormPage(depart: state.pathParameters['depart']),
        ),
      ],
    ),
    GoRoute(
      path: ':id',
      builder: (_, state) => ModeleFormPage(id: state.pathParameters['id']),
    ),
  ],
  Section.documents => [
    GoRoute(
      path: ':id',
      builder: (_, state) => DocumentPage(id: state.pathParameters['id']!),
    ),
  ],
  _ => const [],
};
