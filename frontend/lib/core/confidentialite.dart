import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api/adresse_api.dart';

/// Ouvre une page dans le navigateur de l’appareil.
final ouvrirPageProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (page) => launchUrl(page, mode: LaunchMode.externalApplication),
);

/// La page de confidentialité, publiée par le serveur en français et en
/// anglais. Le Play Store demande un lien dans l’application.
Future<void> ouvrirConfidentialite(BuildContext context, WidgetRef ref) {
  final langue = Localizations.localeOf(context).languageCode;
  return ref.read(ouvrirPageProvider)(
    Uri.parse('${adresseApi()}/confidentialite#$langue'),
  );
}
