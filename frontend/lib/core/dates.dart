import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// « 14 déc. 2026 à 09:30 », dans la langue de l’application et à l’heure de
/// l’appareil.
String dateEtHeure(BuildContext context, DateTime date) {
  final material = MaterialLocalizations.of(context);
  final locale = date.toLocal();
  return AppLocalizations.of(context).dateEtHeure(
    material.formatShortDate(locale),
    material.formatTimeOfDay(
      TimeOfDay.fromDateTime(locale),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    ),
  );
}
