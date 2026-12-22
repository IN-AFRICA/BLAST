// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Blast';

  @override
  String get accueilSlogan => 'IN AFRICA’s email broadcasting.';

  @override
  String get parametres => 'Settings';

  @override
  String get langue => 'Language';

  @override
  String get langueDescription =>
      'Language of the Blast interface on this device.';

  @override
  String get langueAppareil => 'Device language';

  @override
  String get langueEnregistree => 'Language saved.';

  @override
  String get annuler => 'Cancel';

  @override
  String get developpement => 'Development';

  @override
  String get designSystem => 'Design system';

  @override
  String get designSystemDescription =>
      'Colours, text and components of the IN AFRICA identity.';
}
