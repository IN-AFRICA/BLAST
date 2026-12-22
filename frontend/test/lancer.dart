import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:blast/core/auth/auth_service.dart';
import 'package:blast/core/auth/session.dart';
import 'package:blast/core/settings/langue.dart';
import 'package:blast/main.dart';

class _SessionOuverte extends SessionController {
  @override
  Session? build() => const Session(email: 'test@example.com');
}

/// Démarre Blast, avec une session déjà ouverte sauf si `connecte` est faux.
Future<SharedPreferences> lancer(
  WidgetTester tester, {
  Map<String, Object> enregistre = const {},
  Size? ecran,
  bool connecte = true,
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
      overrides: [
        preferencesProvider.overrideWithValue(preferences),
        ...remplacements,
        if (connecte) sessionProvider.overrideWith(_SessionOuverte.new),
      ],
      child: const BlastApp(),
    ),
  );
  await tester.pumpAndSettle();
  return preferences;
}
