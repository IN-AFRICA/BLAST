import 'dart:convert';

import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html;

import '../contacts/contact.dart';

/// Informations du contact utilisables dans un message. On écrit
/// `{{prenom}}`, ou `{{prenom|à vous}}` pour prévoir une valeur manquante.
enum Variable {
  prenom,
  nom,
  entreprise,
  poste,
  secteur,
  ville,
  province,
  pays,
  email;

  String valeur(Contact contact) => switch (this) {
    prenom => contact.prenom,
    nom => contact.nom,
    entreprise => contact.entreprise,
    poste => contact.poste,
    secteur => contact.secteur,
    ville => contact.ville,
    province => contact.province,
    pays => contact.pays,
    email => contact.email,
  };
}

final _variable = RegExp(r'\{\{\s*([^{}|]*?)\s*(?:\|([^{}]*))?\}\}');

/// Première erreur dans les variables d’un texte, ou null.
///
/// Rend le nom d’une variable inconnue, ou une chaîne vide si des accolades
/// sont mal fermées.
String? erreurVariables(String texte) {
  for (final trouvee in _variable.allMatches(texte)) {
    final nom = trouvee.group(1)!;
    if (!Variable.values.any((v) => v.name == nom)) return nom;
  }
  final reste = texte.replaceAll(_variable, '');
  return reste.contains('{{') || reste.contains('}}') ? '' : null;
}

String _remplacer(
  String texte,
  Contact contact,
  String Function(String) proteger,
) => texte.replaceAllMapped(_variable, (trouvee) {
  final variable = Variable.values
      .where((v) => v.name == trouvee.group(1))
      .firstOrNull;
  // Une faute de frappe reste visible dans l’aperçu.
  if (variable == null) return trouvee.group(0)!;
  final valeur = variable.valeur(contact);
  return proteger(valeur.isEmpty ? trouvee.group(2)?.trim() ?? '' : valeur);
});

/// Objet pour ce contact, sur une seule ligne.
String personnaliserObjet(String objet, Contact contact) =>
    _remplacer(objet, contact, (v) => v).replaceAll(RegExp(r'\s+'), ' ').trim();

/// Corps pour ce contact. Les valeurs sont échappées : le nom d’un contact ne
/// peut pas ajouter de HTML au message.
String personnaliserHtml(String corps, Contact contact) =>
    _remplacer(corps, contact, const HtmlEscape().convert);

const _blocs = {
  'address', 'article', 'blockquote', 'div', 'footer', 'h1', 'h2', 'h3', //
  'h4', 'h5', 'h6', 'header', 'hr', 'ol', 'p', 'section', 'table', 'ul',
};
const _ignores = {'head', 'script', 'style', 'title'};

/// Version texte d’un message, pour les messageries qui n’affichent pas le
/// HTML. Les liens sont écrits à la suite de leur texte.
String texteBrut(String corps) {
  final sortie = StringBuffer();

  void parcourir(dom.Node noeud) {
    if (noeud is dom.Text) {
      sortie.write(noeud.data.replaceAll(RegExp(r'\s+'), ' '));
      return;
    }
    final nom = noeud is dom.Element ? noeud.localName : null;
    if (_ignores.contains(nom)) return;
    if (nom == 'br') sortie.write('\n');
    if (nom == 'img') sortie.write(noeud.attributes['alt'] ?? '');
    if (nom == 'li') sortie.write('\n* ');
    if (nom == 'tr') sortie.write('\n');
    final bloc = _blocs.contains(nom);
    if (bloc) sortie.write('\n\n');
    noeud.nodes.forEach(parcourir);
    if (nom == 'td' || nom == 'th') sortie.write(' ');
    if (nom == 'a') {
      final lien = noeud.attributes['href'] ?? '';
      if (lien.isNotEmpty && lien != noeud.text?.trim()) {
        sortie.write(' ($lien)');
      }
    }
    if (bloc) sortie.write('\n\n');
  }

  parcourir(html.parse(corps).body!);
  return sortie
      .toString()
      .split('\n')
      .map((ligne) => ligne.replaceAll(RegExp(' +'), ' ').trim())
      .join('\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}
