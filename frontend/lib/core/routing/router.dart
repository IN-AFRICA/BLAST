import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/accueil/accueil_page.dart';
import '../../features/administration/administration_page.dart';
import '../../features/campagnes/campagnes_page.dart';
import '../../features/contacts/contacts_page.dart';
import '../../features/design_system/design_system_page.dart';
import '../../features/modeles/modeles_page.dart';
import '../../features/parametres/parametres_page.dart';
import '../../features/segments/segments_page.dart';
import '../../features/statistiques/statistiques_page.dart';
import '../navigation/coquille.dart';
import '../navigation/section.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    routes: [
      // Une branche par section : chacune garde son état quand on en change.
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => Coquille(shell: shell),
        branches: [
          for (final section in Section.values)
            StatefulShellBranch(
              routes: [
                GoRoute(path: section.route, builder: (_, _) => _page(section)),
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
  ),
);

Widget _page(Section section) => switch (section) {
  Section.accueil => const AccueilPage(),
  Section.contacts => const ContactsPage(),
  Section.segments => const SegmentsPage(),
  Section.campagnes => const CampagnesPage(),
  Section.modeles => const ModelesPage(),
  Section.statistiques => const StatistiquesPage(),
  Section.administration => const AdministrationPage(),
  Section.parametres => const ParametresPage(),
};
