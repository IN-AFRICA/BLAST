import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:xml/xml.dart';

import '../../../core/texte.dart';

/// Une ligne du fichier, avec son numéro tel que le montre un tableur.
typedef LigneTableau = ({int numero, List<String> cellules});

/// Contenu d’un fichier CSV ou Excel. Une colonne sans titre a un en-tête vide.
class Tableau {
  const Tableau({required this.entetes, required this.lignes});

  final List<String> entetes;
  final List<LigneTableau> lignes;

  /// Première valeur non vide d’une colonne, pour aider à la reconnaître.
  String exemple(int colonne) {
    for (final ligne in lignes) {
      final valeur = ligne.cellules.elementAtOrNull(colonne) ?? '';
      if (valeur.isNotEmpty) return valeur;
    }
    return '';
  }
}

enum ErreurFichier { tropGros, tropDeLignes, vide, ancienExcel, illisible }

class FichierRefuse implements Exception {
  const FichierRefuse(this.erreur);

  final ErreurFichier erreur;
}

const tailleMaxFichier = 5 * 1024 * 1024;
const lignesMaxFichier = 20000;

/// Taille maximale d’une partie décompressée d’un .xlsx : un petit fichier
/// piégé peut en contenir un énorme.
const _tailleMaxPartie = 60 * 1024 * 1024;
const _colonnesMax = 200;

/// Lit un gros fichier à part, sans figer l’écran.
Future<Tableau> lireFichierEnFond(Uint8List octets) async =>
    octets.length < 100 * 1024
    ? lireFichier(octets)
    : await compute(lireFichier, octets);

/// Lit un CSV ou la première feuille d’un classeur .xlsx. Le format se
/// reconnaît au contenu, pas à l’extension. Lève [FichierRefuse].
Tableau lireFichier(Uint8List octets) {
  if (octets.length > tailleMaxFichier) {
    throw const FichierRefuse(ErreurFichier.tropGros);
  }
  final List<LigneTableau> toutes;
  if (_commencePar(octets, const [0x50, 0x4B, 0x03, 0x04])) {
    toutes = _lireXlsx(octets);
  } else if (_commencePar(octets, const [0xD0, 0xCF, 0x11, 0xE0])) {
    throw const FichierRefuse(ErreurFichier.ancienExcel);
  } else if (octets.contains(0) ||
      _commencePar(octets, const [0x25, 0x50, 0x44, 0x46])) {
    // Un octet nul ou « %PDF » : ce n’est pas du texte.
    throw const FichierRefuse(ErreurFichier.illisible);
  } else {
    toutes = lireCsv(_decoder(octets));
  }

  final lignes = [
    for (final ligne in toutes)
      if (ligne.cellules.any((c) => c.isNotEmpty)) ligne,
  ];
  if (lignes.isEmpty) throw const FichierRefuse(ErreurFichier.vide);

  // Une adresse dans la première ligne : le fichier n’a pas de titres.
  final sansTitres = lignes.first.cellules.any(emailValide);
  final donnees = sansTitres ? lignes : lignes.sublist(1);
  if (donnees.isEmpty) throw const FichierRefuse(ErreurFichier.vide);
  if (donnees.length > lignesMaxFichier) {
    throw const FichierRefuse(ErreurFichier.tropDeLignes);
  }
  final largeur = lignes.fold(
    0,
    (max, l) => l.cellules.length > max ? l.cellules.length : max,
  );
  return Tableau(
    entetes: [
      for (var i = 0; i < largeur; i++)
        sansTitres ? '' : lignes.first.cellules.elementAtOrNull(i) ?? '',
    ],
    lignes: donnees,
  );
}

bool _commencePar(Uint8List octets, List<int> signature) {
  if (octets.length < signature.length) return false;
  for (var i = 0; i < signature.length; i++) {
    if (octets[i] != signature[i]) return false;
  }
  return true;
}

/// UTF-8, sinon Windows-1252 : l’encodage des CSV d’Excel en français.
String _decoder(Uint8List octets) {
  try {
    // Le décodeur retire lui-même la marque d’ordre des octets.
    return utf8.decode(octets);
  } on FormatException {
    return String.fromCharCodes([
      for (final o in octets)
        o >= 0x80 && o < 0xA0 ? _windows1252[o - 0x80] : o,
    ]);
  }
}

/// Caractères 0x80 à 0x9F, les seuls qui diffèrent de Latin-1.
const _windows1252 = [
  0x20AC, 0xFFFD, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021, //
  0x02C6, 0x2030, 0x0160, 0x2039, 0x0152, 0xFFFD, 0x017D, 0xFFFD,
  0xFFFD, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014,
  0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0xFFFD, 0x017E, 0x0178,
];

/// Lit un CSV (RFC 4180) dont le séparateur est deviné sur la première ligne.
List<LigneTableau> lireCsv(String texte) {
  // Excel écrit parfois « sep=; » en tête.
  final indication = RegExp(r'^sep=(.)\r?\n').firstMatch(texte);
  final separateur = indication?.group(1) ?? _separateur(texte);

  final lignes = <LigneTableau>[];
  var cellules = <String>[];
  final cellule = StringBuffer();
  var entreGuillemets = false;
  var numero = indication == null ? 1 : 2;

  void finirCellule() {
    cellules.add(cellule.toString().trim());
    cellule.clear();
  }

  void finirLigne() {
    finirCellule();
    lignes.add((numero: numero++, cellules: cellules));
    cellules = [];
  }

  for (var i = indication?.end ?? 0; i < texte.length; i++) {
    final c = texte[i];
    if (entreGuillemets) {
      if (c != '"') {
        cellule.write(c);
      } else if (i + 1 < texte.length && texte[i + 1] == '"') {
        cellule.write('"');
        i++;
      } else {
        entreGuillemets = false;
      }
    } else if (c == '"' && cellule.toString().trim().isEmpty) {
      cellule.clear();
      entreGuillemets = true;
    } else if (c == separateur) {
      finirCellule();
    } else if (c == '\n' || c == '\r') {
      if (c == '\r' && i + 1 < texte.length && texte[i + 1] == '\n') i++;
      finirLigne();
    } else {
      cellule.write(c);
    }
  }
  if (cellule.isNotEmpty || cellules.isNotEmpty) finirLigne();
  return lignes;
}

String _separateur(String texte) {
  final compte = {';': 0, ',': 0, '\t': 0, '|': 0};
  var entreGuillemets = false;
  for (var i = 0; i < texte.length; i++) {
    final c = texte[i];
    if (c == '"') entreGuillemets = !entreGuillemets;
    if (entreGuillemets) continue;
    if (c == '\n' || c == '\r') break;
    if (compte.containsKey(c)) compte[c] = compte[c]! + 1;
  }
  return compte.entries.reduce((a, b) => b.value > a.value ? b : a).key;
}

List<LigneTableau> _lireXlsx(Uint8List octets) {
  try {
    final archive = ZipDecoder().decodeBytes(octets);

    XmlDocument? partie(String nom) {
      final fichier = archive.findFile(nom);
      if (fichier == null) return null;
      if (fichier.size > _tailleMaxPartie) {
        throw const FichierRefuse(ErreurFichier.tropGros);
      }
      return XmlDocument.parse(utf8.decode(fichier.readBytes()!));
    }

    final textes = [
      for (final si
          in partie('xl/sharedStrings.xml')
                  ?.findAllElements('si', namespaceUri: '*') ??
              const <XmlElement>[])
        _texte(si),
    ];
    final feuille = partie(_premiereFeuille(partie))!;

    final lignes = <LigneTableau>[];
    for (final row in feuille.findAllElements('row', namespaceUri: '*')) {
      final cellules = <String>[];
      for (final c in row.findElements('c', namespaceUri: '*')) {
        final reference = c.getAttribute('r');
        final colonne = reference == null
            ? cellules.length
            : _colonne(reference);
        if (colonne >= _colonnesMax) continue;
        // Excel n’écrit pas les cellules vides : on comble les trous.
        while (cellules.length <= colonne) {
          cellules.add('');
        }
        final v =
            c.findElements('v', namespaceUri: '*').firstOrNull?.innerText ?? '';
        cellules[colonne] = switch (c.getAttribute('t')) {
          's' => textes[int.parse(v)],
          'inlineStr' => _texte(c),
          // Erreur de formule, comme #N/A.
          'e' => '',
          _ => v,
        }.trim();
      }
      final numero = int.tryParse(row.getAttribute('r') ?? '');
      lignes.add((
        numero: numero ?? (lignes.lastOrNull?.numero ?? 0) + 1,
        cellules: cellules,
      ));
    }
    return lignes;
  } on FichierRefuse {
    rethrow;
  } catch (_) {
    // Archive abîmée, XML incorrect ou autre type de document zippé.
    throw const FichierRefuse(ErreurFichier.illisible);
  }
}

/// Chemin de la première feuille dans l’ordre des onglets.
String _premiereFeuille(XmlDocument? Function(String) partie) {
  final onglet = partie('xl/workbook.xml')!
      .findAllElements('sheet', namespaceUri: '*')
      .first;
  final id = onglet.attributes
      .firstWhere((a) => a.name.local == 'id' && a.name.prefix != null)
      .value;
  final cible = partie('xl/_rels/workbook.xml.rels')!
      .findAllElements('Relationship', namespaceUri: '*')
      .firstWhere((r) => r.getAttribute('Id') == id)
      .getAttribute('Target')!;
  return cible.startsWith('/') ? cible.substring(1) : 'xl/$cible';
}

/// Texte d’une cellule, sans les annotations phonétiques.
String _texte(XmlElement element) => element
    .findAllElements('t', namespaceUri: '*')
    .where((t) => t.parentElement?.name.local != 'rPh')
    .map((t) => t.innerText)
    .join();

/// « C12 » donne 2, « AA1 » donne 26.
int _colonne(String reference) {
  var colonne = 0;
  for (final code in reference.toUpperCase().codeUnits) {
    if (code < 0x41 || code > 0x5A) break;
    colonne = colonne * 26 + code - 0x40;
  }
  return colonne - 1;
}
