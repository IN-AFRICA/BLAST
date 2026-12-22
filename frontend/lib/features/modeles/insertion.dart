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
