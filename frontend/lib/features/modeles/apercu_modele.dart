import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';

import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../contacts/contact.dart';
import 'variables.dart';

/// Contacts d’exemple : l’un complet, l’autre dont on ne connaît que l’adresse,
/// pour voir ce que donnent les variables sans valeur.
const _complet = Contact(
  id: '',
  email: 'aline.exemple@entreprise.example',
  prenom: 'Aline',
  nom: 'Exemple',
  entreprise: 'Mines du Plateau',
  poste: 'Responsable des achats',
  secteur: 'Mines',
  ville: 'Kolwezi',
  province: 'Lualaba',
  pays: 'RD Congo',
);
const _incomplet = Contact(
  id: '',
  email: 'contact@entreprise.example',
  nom: '',
);

/// Le message tel qu’un destinataire le verra, à peu de chose près : chaque
/// messagerie a son propre rendu.
///
/// Le HTML devient des widgets Flutter : aucun script ne s’exécute, et les
/// liens ne s’ouvrent pas.
class ApercuModele extends StatefulWidget {
  const ApercuModele({super.key, required this.objet, required this.html});

  final String objet;
  final String html;

  @override
  State<ApercuModele> createState() => _ApercuModeleState();
}

class _ApercuModeleState extends State<ApercuModele> {
  Contact _contact = _complet;
  bool _texte = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final corps = personnaliserHtml(widget.html, _contact);
    final objet = personnaliserObjet(widget.objet, _contact);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            spacing: Espace.xs,
            children: [
              ChoiceChip(
                label: Text(l10n.contactComplet),
                selected: _contact == _complet,
                onSelected: (_) => setState(() => _contact = _complet),
              ),
              ChoiceChip(
                label: Text(l10n.contactIncomplet),
                selected: _contact == _incomplet,
                onSelected: (_) => setState(() => _contact = _incomplet),
              ),
              FilterChip(
                label: Text(l10n.versionTexte),
                selected: _texte,
                onSelected: (oui) => setState(() => _texte = oui),
              ),
            ],
          ),
        ),
        const SizedBox(height: Espace.m),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: BrandColors.encreTrait),
            borderRadius: BorderRadius.circular(Rayon.champ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(Espace.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  objet.isEmpty ? l10n.sansObjet : objet,
                  style: text.titleLarge,
                ),
                const SizedBox(height: Espace.xxs),
                Text(l10n.apercuPour(_contact.email), style: text.bodySmall),
                const Divider(height: Espace.xl),
                if (_texte)
                  Text(texteBrut(corps), style: text.bodyMedium)
                else
                  HtmlWidget(
                    corps,
                    textStyle: text.bodyMedium,
                    // Un aperçu ne sort pas de Blast.
                    onTapUrl: (_) => true,
                  ),
                const Divider(height: Espace.xl),
                Text(l10n.piedMessage, style: text.bodySmall),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
