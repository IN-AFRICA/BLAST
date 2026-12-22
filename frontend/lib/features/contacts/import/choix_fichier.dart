import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'lecture_fichier.dart';

typedef FichierChoisi = ({String nom, Uint8List octets});

/// Ouvre le sélecteur de fichiers du système. Renvoie null si la personne
/// annule. Remplacé dans les tests.
final choisirFichierProvider = Provider<Future<FichierChoisi?> Function()>(
  (ref) => _choisir,
);

const _types = XTypeGroup(
  label: 'CSV, Excel',
  extensions: ['csv', 'xlsx'],
  mimeTypes: [
    'text/csv',
    'text/comma-separated-values',
    // Certains téléphones donnent ce type aux fichiers CSV.
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  ],
  uniformTypeIdentifiers: [
    'public.comma-separated-values-text',
    'org.openxmlformats.spreadsheetml.sheet',
  ],
);

Future<FichierChoisi?> _choisir() async {
  final fichier = await openFile(acceptedTypeGroups: const [_types]);
  if (fichier == null) return null;
  // Avant de lire : un très gros fichier remplirait la mémoire.
  if (await fichier.length() > tailleMaxFichier) {
    throw const FichierRefuse(ErreurFichier.tropGros);
  }
  return (nom: fichier.name, octets: await fichier.readAsBytes());
}
