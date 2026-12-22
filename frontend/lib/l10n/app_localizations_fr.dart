// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Blast';

  @override
  String get accueilSlogan => 'La diffusion d’e-mails d’IN AFRICA.';

  @override
  String get parametres => 'Paramètres';

  @override
  String get langue => 'Langue';

  @override
  String get langueDescription =>
      'Langue de l’interface de Blast, sur cet appareil.';

  @override
  String get langueAppareil => 'Langue de l’appareil';

  @override
  String get langueEnregistree => 'Langue enregistrée.';

  @override
  String get annuler => 'Annuler';

  @override
  String get developpement => 'Développement';

  @override
  String get designSystem => 'Design system';

  @override
  String get designSystemDescription =>
      'Couleurs, textes et composants de l’identité IN AFRICA.';
}
