import 'package:flutter/material.dart';

import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'insertion.dart';
import 'menu_variables.dart';

/// Contenu écrit en HTML, avec des boutons pour les balises courantes.
class EditeurHtml extends StatefulWidget {
  const EditeurHtml({
    super.key,
    required this.controleur,
    required this.onChange,
    required this.validator,
  });

  final TextEditingController controleur;
  final VoidCallback onChange;
  final FormFieldValidator<String> validator;

  @override
  State<EditeurHtml> createState() => _EditeurHtmlState();
}

class _EditeurHtmlState extends State<EditeurHtml> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _inserer(String avant, [String apres = '', String defaut = '']) {
    widget.controleur.value = entourer(
      widget.controleur.value,
      avant: avant,
      apres: apres,
      defaut: defaut,
    );
    widget.onChange();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void balise(String avant, String apres, [String? defaut]) =>
        _inserer(avant, apres, defaut ?? l10n.votreTexte);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espace.xs,
      children: [
        // Sur une seule ligne, même sur un petit téléphone.
        Row(
          children: [
            for (final (icone, nom, action) in [
              (Icons.title, l10n.titre, () => balise('<h1>', '</h1>\n')),
              (Icons.notes, l10n.paragraphe, () => balise('<p>', '</p>\n')),
              (
                Icons.format_bold,
                l10n.gras,
                () => balise('<strong>', '</strong>'),
              ),
              (
                Icons.format_list_bulleted,
                l10n.liste,
                () => balise('<ul>\n  <li>', '</li>\n</ul>\n'),
              ),
              (
                Icons.link,
                l10n.lien,
                () => balise('<a href="https://">', '</a>'),
              ),
              (
                Icons.smart_button_outlined,
                l10n.bouton,
                () => balise(
                  '<p><a href="https://" style="display: inline-block; '
                      'padding: 12px 24px; background-color: #004AAD; '
                      'color: #FFFFFF; text-decoration: none">',
                  '</a></p>\n',
                ),
              ),
              (
                Icons.image_outlined,
                l10n.image,
                () => balise(
                  '<img src="https://" alt="',
                  '" style="max-width: 100%">\n',
                  l10n.descriptionImage,
                ),
              ),
            ])
              Flexible(
                child: IconButton(
                  tooltip: nom,
                  onPressed: action,
                  icon: Icon(icone),
                ),
              ),
            Flexible(
              child: MenuVariables(onChoisir: (v) => _inserer('{{$v}}')),
            ),
          ],
        ),
        TextFormField(
          controller: widget.controleur,
          focusNode: _focus,
          onChanged: (_) => widget.onChange(),
          validator: widget.validator,
          minLines: 12,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          autocorrect: false,
          style: Theme.of(context).textTheme.bodySmall!
              .copyWith(color: BrandColors.encre),
          decoration: InputDecoration(
            labelText: l10n.contenuHtml,
            alignLabelWithHint: true,
            helperText: l10n.variablesAide('{{prenom|à vous}}'),
            helperMaxLines: 3,
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }
}
