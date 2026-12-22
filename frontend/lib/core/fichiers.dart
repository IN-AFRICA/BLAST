import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Enregistre un fichier à l’endroit choisi ; rend faux si la personne annule.
typedef EnregistrerFichier = Future<bool> Function(
  String nom,
  Uint8List octets,
);

/// Null sur téléphone et tablette, où le système n’a pas de « Enregistrer
/// sous ». Sur le web, le navigateur télécharge le fichier.
final enregistrerFichierProvider = Provider<EnregistrerFichier?>((ref) {
  final possible =
      kIsWeb ||
      switch (defaultTargetPlatform) {
        TargetPlatform.windows ||
        TargetPlatform.macOS ||
        TargetPlatform.linux => true,
        _ => false,
      };
  return possible ? _enregistrer : null;
});

Future<bool> _enregistrer(String nom, Uint8List octets) async {
  final lieu = await getSaveLocation(suggestedName: nom);
  if (lieu == null) return false;
  await XFile.fromData(
    octets,
    name: nom,
    mimeType: 'text/csv',
  ).saveTo(lieu.path);
  return true;
}
