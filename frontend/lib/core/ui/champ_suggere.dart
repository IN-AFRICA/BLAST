import 'package:flutter/material.dart';

import '../texte.dart';

/// Champ de texte libre qui propose les valeurs déjà utilisées, pour éviter
/// « Mines », « mines » et « Secteur minier » dans la même base.
class ChampSuggere extends StatefulWidget {
  const ChampSuggere({
    super.key,
    required this.controller,
    required this.libelle,
    required this.suggestions,
  });

  final TextEditingController controller;
  final String libelle;
  final List<String> suggestions;

  @override
  State<ChampSuggere> createState() => _ChampSuggereState();
}

class _ChampSuggereState extends State<ChampSuggere> {
  static const _hauteurListe = 200.0;

  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Autocomplete<String>(
      textEditingController: widget.controller,
      focusNode: _focus,
      optionsMaxHeight: _hauteurListe,
      optionsBuilder: (saisie) {
        final debut = simplifier(saisie.text);
        return widget.suggestions.where(
          (s) => s != saisie.text && simplifier(s).startsWith(debut),
        );
      },
      // Entrée garde le texte tapé : une suggestion se choisit d’un appui.
      fieldViewBuilder: (context, controller, focus, _) => TextFormField(
        controller: controller,
        focusNode: focus,
        textInputAction: TextInputAction.next,
        // Garde la place des suggestions sous le champ, au dessus du clavier.
        scrollPadding: const EdgeInsets.fromLTRB(
          20,
          20,
          20,
          _hauteurListe + 20,
        ),
        decoration: InputDecoration(labelText: widget.libelle),
      ),
    );
  }
}
