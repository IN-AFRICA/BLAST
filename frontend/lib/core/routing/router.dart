import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/accueil/accueil_page.dart';
import '../../features/design_system/design_system_page.dart';
import '../../features/parametres/parametres_page.dart';

abstract final class Routes {
  static const accueil = '/';
  static const parametres = '/parametres';

  /// Vitrine du design system, en mode développement seulement.
  static const designSystem = '/design';
}

final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    routes: [
      GoRoute(path: Routes.accueil, builder: (_, _) => const AccueilPage()),
      GoRoute(
        path: Routes.parametres,
        builder: (_, _) => const ParametresPage(),
      ),
      if (kDebugMode)
        GoRoute(
          path: Routes.designSystem,
          builder: (_, _) => const DesignSystemPage(),
        ),
    ],
  ),
);
