import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef FichierChoisi = ({String nom, Uint8List octets});

/// Le serveur n’accepte pas plus.
const _tailleMax = 10 * 1024 * 1024;

class FichierTropGros implements Exception {
  const FichierTropGros();
}

enum GenreFichier {
  image(
    XTypeGroup(
      extensions: ['png', 'jpg', 'jpeg', 'webp'],
      mimeTypes: ['image/png', 'image/jpeg', 'image/webp'],
      uniformTypeIdentifiers: [
        'public.png',
        'public.jpeg',
        'org.webmproject.webp',
      ],
    ),
  ),
  document(
    XTypeGroup(
      extensions: ['pdf', 'docx', 'xlsx', 'pptx', 'png', 'jpg', 'jpeg'],
      mimeTypes: [
        'application/pdf',
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        'application/vnd.openxmlformats-officedocument.presentationml.presentation',
        'image/png',
        'image/jpeg',
      ],
      uniformTypeIdentifiers: [
        'com.adobe.pdf',
        'org.openxmlformats.wordprocessingml.document',
        'org.openxmlformats.spreadsheetml.sheet',
        'org.openxmlformats.presentationml.presentation',
        'public.png',
        'public.jpeg',
      ],
    ),
  );

  const GenreFichier(this._types);
  final XTypeGroup _types;
}

/// Ouvre le sélecteur du système ; null si la personne annule. Lève
/// [FichierTropGros] avant de lire un fichier que le serveur refuserait.
final selecteurFichierProvider =
    Provider<Future<FichierChoisi?> Function(GenreFichier)>((ref) => _choisir);

Future<FichierChoisi?> _choisir(GenreFichier genre) async {
  final fichier = await openFile(acceptedTypeGroups: [genre._types]);
  if (fichier == null) return null;
  if (await fichier.length() > _tailleMax) throw const FichierTropGros();
  return (nom: fichier.name, octets: await fichier.readAsBytes());
}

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
