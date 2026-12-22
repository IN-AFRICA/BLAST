import 'package:flutter/material.dart';

import '../../core/brand/blast_logo.dart';
import '../../core/brand/brand_mark.dart';
import '../../core/theme/bouton_styles.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/arche.dart';
import '../../core/ui/confirmer.dart';
import '../../core/ui/etiquette.dart';

/// Vitrine du design system, en mode développement seulement (voir router.dart).
///
/// Elle montre chaque jeton et chaque composant tels que le thème les dessine :
/// la regarder après toute modification du thème.
class DesignSystemPage extends StatefulWidget {
  const DesignSystemPage({super.key});

  @override
  State<DesignSystemPage> createState() => _DesignSystemPageState();
}

class _DesignSystemPageState extends State<DesignSystemPage> {
  bool _case = true;
  bool _interrupteur = true;
  String _radio = 'tous';
  Set<String> _segment = {'semaine'};
  final _puces = {'Mines'};
  double _curseur = 0.4;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(title: const Text('Design system')),
        body: ListView(
          padding: const EdgeInsets.all(Espace.l),
          children: [
            _Section('Logo', [
              Wrap(
                spacing: Espace.l,
                runSpacing: Espace.m,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const BlastLogo(hauteur: 56),
                  const BlastLogo.icone(hauteur: 56),
                  const BrandMark(size: 56),
                  const BrandMark(size: 56, color: BrandColors.encre),
                  Container(
                    padding: const EdgeInsets.all(Espace.m),
                    decoration: const BoxDecoration(
                      color: BrandColors.encre,
                      borderRadius: BorderRadius.all(
                        Radius.circular(Rayon.champ),
                      ),
                    ),
                    child: const BrandMark(size: 40, color: BrandColors.blanc),
                  ),
                  const BrandMark(size: 56, capsule: false),
                ],
              ),
            ]),
            _Section('Couleurs', [
              Wrap(
                spacing: Espace.s,
                runSpacing: Espace.s,
                children: const [
                  _Nuance('Cobalt', BrandColors.cobalt, '#004AAD'),
                  _Nuance('Cobalt foncé', BrandColors.cobaltFonce, '#003680'),
                  _Nuance('Cuivre', BrandColors.cuivre, '#B4571F'),
                  _Nuance('Cuivre clair', BrandColors.cuivreClair, '#F0A876'),
                  _Nuance('Encre', BrandColors.encre, '#041428'),
                  _Nuance('Ciel', BrandColors.ciel, '#CFE6F8'),
                  _Nuance('Brume', BrandColors.brume, '#EEF6FC'),
                  _Nuance('Succès', BrandColors.succes, '#0D8541'),
                ],
              ),
            ]),
            _Section('Typographie', [
              for (final (nom, style) in [
                ('displayLarge, titre-1', text.displayLarge),
                ('displaySmall, titre-2', text.displaySmall),
                ('headlineSmall, titre-3', text.headlineSmall),
                ('titleLarge', text.titleLarge),
                ('bodyLarge, texte courant', text.bodyLarge),
                ('bodyMedium', text.bodyMedium),
                ('bodySmall, texte secondaire', text.bodySmall),
                ('labelLarge, boutons', text.labelLarge),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: Espace.s),
                  child: Text('$nom : Campagne de décembre', style: style),
                ),
            ]),
            _Section('Boutons', [
              Wrap(
                spacing: Espace.s,
                runSpacing: Espace.s,
                children: [
                  FilledButton(
                    onPressed: () {},
                    child: const Text('Principal'),
                  ),
                  FilledButton.tonal(
                    onPressed: () {},
                    child: const Text('Secondaire'),
                  ),
                  OutlinedButton(
                    onPressed: () {},
                    child: const Text('Contour'),
                  ),
                  TextButton(onPressed: () {}, child: const Text('Discret')),
                  FilledButton(
                    style: BoutonStyles.danger,
                    onPressed: () {},
                    child: const Text('Danger'),
                  ),
                  TextButton(
                    style: BoutonStyles.lienDanger,
                    onPressed: () {},
                    child: const Text('Supprimer'),
                  ),
                  FilledButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.send_outlined, size: 18),
                    label: const Text('Avec icône'),
                  ),
                  const FilledButton(onPressed: null, child: Text('Désactivé')),
                ],
              ),
              const SizedBox(height: Espace.m),
              Wrap(
                spacing: Espace.s,
                runSpacing: Espace.s,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final taille in TailleBouton.values)
                    FilledButton(
                      style: BoutonStyles.taille(taille),
                      onPressed: () {},
                      child: Text('Taille ${taille.name}'),
                    ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.more_horiz),
                  ),
                ],
              ),
              const SizedBox(height: Espace.m),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(Espace.l),
                  child: Wrap(
                    spacing: Espace.s,
                    runSpacing: Espace.s,
                    children: [
                      ElevatedButton(
                        onPressed: () {},
                        child: const Text('Blanc sur brume'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: Espace.s),
              Container(
                padding: const EdgeInsets.all(Espace.l),
                decoration: const BoxDecoration(
                  color: BrandColors.encre,
                  borderRadius: BorderRadius.all(Radius.circular(Rayon.carte)),
                ),
                child: Wrap(
                  spacing: Espace.s,
                  runSpacing: Espace.s,
                  children: [
                    FilledButton(
                      style: BoutonStyles.surSombre,
                      onPressed: () {},
                      child: const Text('Sur fond sombre'),
                    ),
                    TextButton(
                      style: BoutonStyles.discretSurSombre,
                      onPressed: () {},
                      child: const Text('Discret'),
                    ),
                  ],
                ),
              ),
            ]),
            _Section('Champs', [
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Objet du message',
                  hintText: 'Nouvelles de décembre',
                ),
              ),
              const SizedBox(height: Espace.m),
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Adresse de test',
                  errorText: 'Cette adresse n’est pas valide.',
                ),
              ),
              const SizedBox(height: Espace.m),
              const TextField(
                enabled: false,
                decoration: InputDecoration(labelText: 'Désactivé'),
              ),
              const SizedBox(height: Espace.m),
              DropdownMenu<String>(
                label: const Text('Segment'),
                width: 320,
                initialSelection: 'mines',
                dropdownMenuEntries: const [
                  DropdownMenuEntry(value: 'mines', label: 'Clients miniers'),
                  DropdownMenuEntry(value: 'ong', label: 'ONG partenaires'),
                ],
              ),
              const SizedBox(height: Espace.m),
              const SearchBar(
                hintText: 'Rechercher un contact',
                leading: Icon(Icons.search),
              ),
            ]),
            _Section('Commandes', [
              CheckboxListTile(
                value: _case,
                onChanged: (v) => setState(() => _case = v ?? false),
                title: const Text('Consentement reçu'),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              RadioGroup<String>(
                groupValue: _radio,
                onChanged: (v) => setState(() => _radio = v ?? _radio),
                child: const Column(
                  children: [
                    RadioListTile(
                      value: 'tous',
                      title: Text('Tous les contacts'),
                    ),
                    RadioListTile(value: 'segment', title: Text('Un segment')),
                  ],
                ),
              ),
              SwitchListTile(
                value: _interrupteur,
                onChanged: (v) => setState(() => _interrupteur = v),
                title: const Text('Suivre les clics'),
              ),
              const SizedBox(height: Espace.s),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'jour', label: Text('Jour')),
                  ButtonSegment(value: 'semaine', label: Text('Semaine')),
                  ButtonSegment(value: 'mois', label: Text('Mois')),
                ],
                selected: _segment,
                showSelectedIcon: false,
                onSelectionChanged: (v) => setState(() => _segment = v),
              ),
              const SizedBox(height: Espace.m),
              Wrap(
                spacing: Espace.xs,
                children: [
                  for (final nom in ['Mines', 'Lubumbashi', 'ONG'])
                    FilterChip(
                      label: Text(nom),
                      selected: _puces.contains(nom),
                      onSelected: (oui) => setState(
                        () => oui ? _puces.add(nom) : _puces.remove(nom),
                      ),
                    ),
                ],
              ),
              Slider(
                value: _curseur,
                onChanged: (v) => setState(() => _curseur = v),
              ),
            ]),
            _Section('Étiquettes de statut', [
              const Wrap(
                spacing: Espace.xs,
                runSpacing: Espace.xs,
                children: [
                  Etiquette('Brouillon'),
                  Etiquette('Programmée', ton: TonEtiquette.actif),
                  Etiquette('Bloquée', ton: TonEtiquette.alerte),
                  Etiquette('Envoyée', ton: TonEtiquette.succes),
                  Etiquette('Archivée', ton: TonEtiquette.discret),
                  Badge(label: Text('3'), child: Icon(Icons.mail_outline)),
                ],
              ),
            ]),
            _Section('Surfaces', [
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(Espace.l),
                  child: Text(
                    'Carte : segment des clients miniers, 1 240 contacts.',
                  ),
                ),
              ),
              const SizedBox(height: Espace.m),
              const Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: Arche(child: ColoredBox(color: BrandColors.ciel)),
                  ),
                  SizedBox(width: Espace.m),
                  SizedBox(
                    width: 100,
                    child: Arche(
                      ratio: 2 / 3,
                      child: ColoredBox(color: BrandColors.cuivreClair),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Espace.m),
              const LinearProgressIndicator(value: 0.6),
              const SizedBox(height: Espace.m),
              const TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  Tab(text: 'Contacts'),
                  Tab(text: 'Segments'),
                  Tab(text: 'Campagnes'),
                ],
              ),
            ]),
            _Section('Fenêtres et messages', [
              Wrap(
                spacing: Espace.s,
                runSpacing: Espace.s,
                children: [
                  FilledButton.tonal(
                    onPressed: () => confirmer(
                      context,
                      titre: 'Lancer la campagne ?',
                      message: '1 240 contacts recevront ce message.',
                      action: 'Lancer',
                    ),
                    child: const Text('Confirmation'),
                  ),
                  FilledButton.tonal(
                    onPressed: () => confirmer(
                      context,
                      titre: 'Supprimer ces contacts ?',
                      message: 'Leurs adresses restent dans la liste de suppression.',
                      action: 'Supprimer',
                      danger: true,
                    ),
                    child: const Text('Confirmation danger'),
                  ),
                  FilledButton.tonal(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Campagne enregistrée.')),
                    ),
                    child: const Text('Message'),
                  ),
                  FilledButton.tonal(
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      builder: (context) => const Padding(
                        padding: EdgeInsets.fromLTRB(
                          Espace.l,
                          0,
                          Espace.l,
                          Espace.xl,
                        ),
                        child: Text('Feuille du bas : actions sur un contact.'),
                      ),
                    ),
                    child: const Text('Feuille du bas'),
                  ),
                ],
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.titre, this.enfants);

  final String titre;
  final List<Widget> enfants;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Espace.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titre, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: Espace.m),
          ...enfants,
        ],
      ),
    );
  }
}

class _Nuance extends StatelessWidget {
  const _Nuance(this.nom, this.couleur, this.hex);

  final String nom;
  final Color couleur;
  final String hex;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: 132,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 64,
            decoration: BoxDecoration(
              color: couleur,
              borderRadius: const BorderRadius.all(
                Radius.circular(Rayon.champ),
              ),
              border: Border.all(color: BrandColors.encreTrait),
            ),
          ),
          const SizedBox(height: Espace.xxs),
          Text(nom, style: text.labelLarge),
          Text(hex, style: text.bodySmall),
        ],
      ),
    );
  }
}
