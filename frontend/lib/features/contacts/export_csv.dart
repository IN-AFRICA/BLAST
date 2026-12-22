import 'dart:convert';
import 'dart:typed_data';

import 'contact.dart';

/// CSV des contacts pour Excel : point-virgule, UTF-8 avec marque d’ordre.
///
/// PROVISOIRE : le serveur produira ce fichier, avec les mêmes protections.
Uint8List contactsEnCsv(Iterable<Contact> contacts) {
  final lignes = [
    const [
      'E-mail', 'Prénom', 'Nom', 'Entreprise', 'Poste', 'Secteur', //
      'Effectif', 'Catégorie', 'Ville', 'Province', 'Pays',
      'Centres d’intérêt',
    ],
    for (final c in contacts)
      [
        c.email, c.prenom, c.nom, c.entreprise, c.poste, c.secteur, //
        c.taille, c.categorie, c.ville, c.province, c.pays, c.tags.join(', '),
      ],
  ];
  final texte = lignes.map((l) => l.map(celluleCsv).join(';')).join('\r\n');
  return Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode('$texte\r\n')]);
}

/// Un tableur exécute une cellule qui commence par l’un de ces caractères. Une
/// apostrophe en fait du simple texte.
String celluleCsv(String valeur) {
  final neutre = valeur.startsWith(RegExp('[=+\\-@\t\r]'))
      ? "'$valeur"
      : valeur;
  return neutre.contains(RegExp('[;"\r\n]'))
      ? '"${neutre.replaceAll('"', '""')}"'
      : neutre;
}
