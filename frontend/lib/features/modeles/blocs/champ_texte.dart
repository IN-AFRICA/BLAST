import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../insertion.dart';
import '../menu_variables.dart';
import 'bloc_message.dart';
import 'texte_enrichi.dart';

/// Texte d’un bloc, avec sa mise en forme et ses variables.
class ChampTexte extends StatefulWidget {
  const ChampTexte({
    super.key,
    required this.libelle,
    required this.valeur,
    required this.onChange,
    this.long = false,
  });

  final String libelle;
  final String valeur;
  final ValueChanged<String> onChange;

  /// Sur plusieurs lignes, avec les liens et les listes.
  final bool long;

  @override
  State<ChampTexte> createState() => _ChampTexteState();
}

class _ChampTexteState extends State<ChampTexte> {
  late final _texte = TexteEnrichiController(text: widget.valeur);
  final _focus = FocusNode();

  @override
  void dispose() {
    _texte.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _changer(TextEditingValue valeur) {
    _texte.value = valeur;
    widget.onChange(valeur.text);
    _focus.requestFocus();
  }

  void _entourer(String avant, [String apres = '', String defaut = '']) =>
      _changer(
        entourer(_texte.value, avant: avant, apres: apres, defaut: defaut),
      );

  Future<void> _lier() async {
    // L’ouverture de la fenêtre retire le curseur du champ.
    final valeur = _texte.value;
    final lien = await showDialog<String>(
      context: context,
      builder: (_) => const _DialogueLien(),
    );
    if (lien == null || !mounted) return;
    _changer(
      entourer(
        valeur,
        avant: '[',
        apres: ']($lien)',
        defaut: AppLocalizations.of(context).lien,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final variables = MenuVariables(onChoisir: (v) => _entourer('{{$v}}'));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.long)
          Padding(
            padding: const EdgeInsets.only(bottom: Espace.xs),
            child: Row(
              children: [
                for (final (icone, nom, action) in [
                  (
                    Icons.format_bold,
                    l10n.gras,
                    () => _entourer('**', '**', l10n.votreTexte),
                  ),
                  (
                    Icons.format_italic,
                    l10n.italique,
                    () => _entourer('*', '*', l10n.votreTexte),
                  ),
                  (Icons.link, l10n.lien, _lier),
                  (
                    Icons.format_list_bulleted,
                    l10n.liste,
                    () => _changer(basculerListe(_texte.value)),
                  ),
                ])
                  IconButton(
                    tooltip: nom,
                    onPressed: action,
                    icon: Icon(icone),
                  ),
                variables,
              ],
            ),
          ),
        TextField(
          controller: _texte,
          focusNode: _focus,
          onChanged: widget.onChange,
          minLines: widget.long ? 4 : 1,
          maxLines: widget.long ? 10 : 3,
          keyboardType: widget.long ? TextInputType.multiline : null,
          textInputAction: widget.long ? null : TextInputAction.done,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: widget.libelle,
            alignLabelWithHint: true,
            suffixIcon: widget.long
                ? null
                : Padding(
                    padding: const EdgeInsets.only(right: Espace.xxs),
                    child: variables,
                  ),
          ),
        ),
      ],
    );
  }
}

class _DialogueLien extends StatefulWidget {
  const _DialogueLien();

  @override
  State<_DialogueLien> createState() => _DialogueLienState();
}

class _DialogueLienState extends State<_DialogueLien> {
  final _lien = TextEditingController(text: 'https://');
  bool _invalide = false;

  @override
  void dispose() {
    _lien.dispose();
    super.dispose();
  }

  void _valider() {
    final lien = _lien.text.trim();
    // Une parenthèse fermerait le lien dans le texte.
    if (lienValide(lien) && !lien.contains(RegExp('[()]'))) {
      Navigator.of(context).pop(lien);
    } else {
      setState(() => _invalide = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.lien),
      content: SizedBox(
        width: 420,
        child: TextField(
          controller: _lien,
          autofocus: true,
          autocorrect: false,
          keyboardType: TextInputType.url,
          onSubmitted: (_) => _valider(),
          decoration: InputDecoration(
            labelText: l10n.adresseLien,
            errorText: _invalide ? l10n.lienInvalide : null,
          ),
        ),
      ),
      actions: [
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.annuler),
        ),
        FilledButton(onPressed: _valider, child: Text(l10n.ajouter)),
      ],
    );
  }
}
