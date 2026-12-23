import 'package:flutter/widgets.dart';

/// Place [avant] et [apres] autour de la sélection, ou de [defaut] si rien
/// n’est sélectionné, puis sélectionne ce qui reste à remplacer.
///
/// Sans curseur connu, l’ajout se fait à la fin.
TextEditingValue entourer(
  TextEditingValue valeur, {
  required String avant,
  String apres = '',
  String defaut = '',
}) {
  final texte = valeur.text;
  final selection = valeur.selection.isValid
      ? valeur.selection
      : TextSelection.collapsed(offset: texte.length);
  final choisi = selection.textInside(texte);
  final milieu = choisi.isEmpty ? defaut : choisi;
  final debut = selection.start + avant.length;
  return TextEditingValue(
    text:
        selection.textBefore(texte) +
        avant +
        milieu +
        apres +
        selection.textAfter(texte),
    selection: TextSelection(
      baseOffset: debut,
      extentOffset: debut + milieu.length,
    ),
  );
}

/// Fait des lignes choisies une liste à puces, ou l’inverse.
TextEditingValue basculerListe(TextEditingValue valeur) {
  final texte = valeur.text;
  final selection = valeur.selection.isValid
      ? valeur.selection
      : TextSelection.collapsed(offset: texte.length);
  final debut = selection.start == 0
      ? 0
      : texte.lastIndexOf('\n', selection.start - 1) + 1;
  final suite = texte.indexOf('\n', selection.end);
  final fin = suite < 0 ? texte.length : suite;
  final lignes = texte.substring(debut, fin).split('\n');
  final enListe = lignes.every((l) => l.startsWith('- '));
  final nouveau = [
    for (final l in lignes)
      if (enListe) l.substring(2) else l.startsWith('- ') ? l : '- $l',
  ].join('\n');
  return TextEditingValue(
    text: texte.replaceRange(debut, fin, nouveau),
    selection: TextSelection.collapsed(offset: debut + nouveau.length),
  );
}
