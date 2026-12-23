import 'package:flutter/material.dart';

import '../../../core/theme/brand_colors.dart';

final _marques = RegExp(
  r'\*\*(?=\S)(?<gras>.+?)(?<=\S)\*\*(?!\*)'
  r'|(?<!\*)\*(?=[^\s*])(?<italique>(?:[^*\n]|\*\*[^*\n]+\*\*)+?)(?<=\S)\*(?!\*)'
  r'|\[(?<lien>[^\[\]\n]+)\](?<cible>\((?:https?://|mailto:|tel:)[^\s()]+\))'
  r'|(?<variable>\{\{[^{}]*\}\})',
);

/// Texte d’un bloc, mis en forme comme dans le message : `**gras**`,
/// `*italique*`, `[lien](https://…)` et `{{variable}}`.
///
/// Pendant la saisie, [avecMarques] garde ces signes, en plus clair.
List<InlineSpan> enrichir(String texte, {bool avecMarques = false}) {
  final sortie = <InlineSpan>[];
  final discret = TextStyle(color: BrandColors.encreIndice);
  void marque(String signes) {
    if (avecMarques) sortie.add(TextSpan(text: signes, style: discret));
  }

  var fin = 0;
  for (final trouvee in _marques.allMatches(texte)) {
    if (trouvee.start > fin) {
      sortie.add(TextSpan(text: texte.substring(fin, trouvee.start)));
    }
    fin = trouvee.end;
    if (trouvee.namedGroup('gras') case final gras?) {
      marque('**');
      sortie.add(
        TextSpan(
          style: const TextStyle(fontWeight: FontWeight.w700),
          children: enrichir(gras, avecMarques: avecMarques),
        ),
      );
      marque('**');
    } else if (trouvee.namedGroup('italique') case final italique?) {
      marque('*');
      sortie.add(
        TextSpan(
          style: const TextStyle(fontStyle: FontStyle.italic),
          children: enrichir(italique, avecMarques: avecMarques),
        ),
      );
      marque('*');
    } else if (trouvee.namedGroup('lien') case final lien?) {
      marque('[');
      sortie.add(
        TextSpan(
          style: const TextStyle(
            color: BrandColors.cobalt,
            decoration: TextDecoration.underline,
          ),
          children: enrichir(lien, avecMarques: avecMarques),
        ),
      );
      marque(']${trouvee.namedGroup('cible')}');
    } else {
      final variable = trouvee.namedGroup('variable')!;
      sortie.add(
        TextSpan(
          text: avecMarques ? variable : _nommer(variable),
          style: const TextStyle(
            color: BrandColors.cobaltFonce,
            backgroundColor: BrandColors.ciel,
          ),
        ),
      );
    }
  }
  if (fin < texte.length) sortie.add(TextSpan(text: texte.substring(fin)));
  return sortie;
}

String _nommer(String variable) =>
    variable.substring(2, variable.length - 2).split('|').first.trim();

/// Champ de texte qui montre la mise en forme pendant la saisie.
class TexteEnrichiController extends TextEditingController {
  TexteEnrichiController({super.text});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) => TextSpan(style: style, children: enrichir(text, avecMarques: true));
}
