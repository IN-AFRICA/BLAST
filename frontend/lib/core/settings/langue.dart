import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Préférences de l’appareil, chargées au démarrage (voir main.dart).
final preferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'À fournir au démarrage avec overrideWithValue.',
  ),
);

/// Une langue proposée dans les paramètres, avec son nom dans cette langue.
typedef LangueProposee = ({Locale locale, String nom});

/// Langues de l’interface. Le français est la référence.
const languesProposees = <LangueProposee>[
  (locale: Locale('fr'), nom: 'Français'),
  (locale: Locale('en'), nom: 'English'),
];

/// Langue choisie dans les paramètres ; null suit la langue de l’appareil.
final langueProvider = NotifierProvider<LangueController, Locale?>(
  LangueController.new,
);

class LangueController extends Notifier<Locale?> {
  static const _cle = 'langue';

  @override
  Locale? build() {
    final code = ref.read(preferencesProvider).getString(_cle);
    return _proposee(code);
  }

  Future<void> choisir(Locale? locale) async {
    final preferences = ref.read(preferencesProvider);
    if (locale == null) {
      await preferences.remove(_cle);
    } else {
      await preferences.setString(_cle, locale.languageCode);
    }
    state = _proposee(locale?.languageCode);
  }

  static Locale? _proposee(String? code) {
    for (final langue in languesProposees) {
      if (langue.locale.languageCode == code) return langue.locale;
    }
    return null;
  }
}

/// Langue de l’appareil si Blast la parle, sinon le français.
Locale resoudreLangue(List<Locale>? appareil, Iterable<Locale> disponibles) {
  for (final locale in appareil ?? const <Locale>[]) {
    for (final disponible in disponibles) {
      if (disponible.languageCode == locale.languageCode) return disponible;
    }
  }
  return const Locale('fr');
}
