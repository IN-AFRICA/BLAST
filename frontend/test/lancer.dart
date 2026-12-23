import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:blast/core/auth/auth_service.dart';
import 'package:blast/core/auth/role.dart';
import 'package:blast/core/auth/session.dart';
import 'package:blast/core/settings/langue.dart';
import 'package:blast/main.dart';

import 'fictifs/depots_fictifs.dart';

class _SessionOuverte extends SessionController {
  _SessionOuverte(this._role);

  final Role _role;

  @override
  Session? build() => Session(email: 'test@example.com', role: _role);
}

/// Démarre Blast, avec une session déjà ouverte sauf si `connecte` est faux.
Future<SharedPreferences> lancer(
  WidgetTester tester, {
  Map<String, Object> enregistre = const {},
  Size? ecran,
  bool connecte = true,
  Role role = Role.administrateur,
  List<Override> remplacements = const [],
}) async {
  if (ecran != null) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = ecran;
    addTearDown(tester.view.reset);
  }
  SharedPreferences.setMockInitialValues(enregistre);
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        preferencesProvider.overrideWithValue(preferences),
        ...depotsFictifs,
        ...remplacements,
        if (connecte) sessionProvider.overrideWith(() => _SessionOuverte(role)),
      ],
      child: const BlastApp(ouverture: false),
    ),
  );
  await tester.pumpAndSettle();
  return preferences;
}

/// Laisse répondre un dépôt fictif quand rien ne bouge à l’écran, puis attend
/// la fin des animations.
Future<void> attendre(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pumpAndSettle();
}
