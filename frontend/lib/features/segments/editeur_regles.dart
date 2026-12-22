import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/bouton_styles.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../contacts/contact.dart';
import '../contacts/contacts_repository.dart';
import 'segment.dart';
import 'segment_libelles.dart';

/// Éditeur de l’arbre de règles. Chaque changement rend un nouvel arbre.
class EditeurRegles extends ConsumerWidget {
  const EditeurRegles({
    super.key,
    required this.regles,
    required this.montrerErreurs,
    required this.onChanger,
  });

  final Groupe regles;
  final bool montrerErreurs;
  final ValueChanged<Groupe> onChanger;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Groupe(
    groupe: regles,
    niveau: 0,
    choix: ref.watch(choixFiltresProvider).value,
    montrerErreurs: montrerErreurs,
    onChanger: onChanger,
  );
}

/// Un groupe dans un groupe dans le groupe principal : au delà, plus personne
/// ne sait relire les règles.
const _niveauMax = 2;

class _Groupe extends StatelessWidget {
  const _Groupe({
    super.key,
    required this.groupe,
    required this.niveau,
    required this.choix,
    required this.montrerErreurs,
    required this.onChanger,
    this.onRetirer,
  });

  final Groupe groupe;
  final int niveau;
  final ChoixFiltres? choix;
  final bool montrerErreurs;
  final ValueChanged<Groupe> onChanger;

  /// Null pour le groupe principal.
  final VoidCallback? onRetirer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    void remplacer(int i, Regle regle) =>
        onChanger(groupe.avec(regles: [...groupe.regles]..[i] = regle));
    void retirer(int i) =>
        onChanger(groupe.avec(regles: [...groupe.regles]..removeAt(i)));
    void ajouter(Regle regle) =>
        onChanger(groupe.avec(regles: [...groupe.regles, regle]));

    final contenu = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espace.s,
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<Liaison>(
                initialValue: groupe.liaison,
                isExpanded: true,
                style: text.titleSmall,
                decoration: InputDecoration(labelText: l10n.remplissent),
                items: [
                  for (final liaison in Liaison.values)
                    DropdownMenuItem(
                      value: liaison,
                      child: Text(
                        liaison.libelle(l10n),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (l) => onChanger(groupe.avec(liaison: l)),
              ),
            ),
            if (onRetirer != null)
              IconButton(
                tooltip: l10n.retirerGroupe,
                onPressed: onRetirer,
                icon: const Icon(Icons.close),
              ),
          ],
        ),
        for (final (i, regle) in groupe.regles.indexed)
          switch (regle) {
            Condition() => _Condition(
              key: ObjectKey(regle.cle),
              condition: regle,
              choix: choix,
              montrerErreur: montrerErreurs,
              onChanger: (r) => remplacer(i, r),
              onRetirer: () => retirer(i),
            ),
            Groupe() => _Groupe(
              key: ObjectKey(regle.cle),
              groupe: regle,
              niveau: niveau + 1,
              choix: choix,
              montrerErreurs: montrerErreurs,
              onChanger: (r) => remplacer(i, r),
              onRetirer: () => retirer(i),
            ),
          },
        if (groupe.regles.isEmpty)
          Text(
            l10n.groupeVide,
            style: text.bodySmall!.copyWith(
              color: montrerErreurs ? BrandColors.cuivre : null,
            ),
          ),
        Wrap(
          children: [
            TextButton.icon(
              style: BoutonStyles.taille(TailleBouton.petit),
              onPressed: () => ajouter(Condition()),
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.condition),
            ),
            if (niveau < _niveauMax)
              TextButton.icon(
                style: BoutonStyles.taille(TailleBouton.petit),
                onPressed: () => ajouter(
                  Groupe(
                    // Le cas le plus courant : une alternative ou une exclusion.
                    liaison: groupe.liaison == Liaison.toutes
                        ? Liaison.auMoinsUne
                        : Liaison.toutes,
                    regles: [Condition()],
                  ),
                ),
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.groupe),
              ),
          ],
        ),
      ],
    );
    if (niveau == 0) return contenu;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: BrandColors.encreBordure),
        borderRadius: BorderRadius.circular(Rayon.image),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Espace.s,
          Espace.m,
          Espace.s,
          Espace.xxs,
        ),
        child: contenu,
      ),
    );
  }
}

class _Condition extends StatelessWidget {
  const _Condition({
    super.key,
    required this.condition,
    required this.choix,
    required this.montrerErreur,
    required this.onChanger,
    required this.onRetirer,
  });

  final Condition condition;
  final ChoixFiltres? choix;
  final bool montrerErreur;
  final ValueChanged<Condition> onChanger;
  final VoidCallback onRetirer;

  List<String> _valeursConnues() {
    final choix = this.choix;
    if (choix == null) return const [];
    return switch (condition.champ) {
      ChampSegment.secteur => choix.secteurs,
      ChampSegment.ville => choix.villes,
      ChampSegment.province => choix.provinces,
      ChampSegment.pays => choix.pays,
      ChampSegment.categorie => choix.categories,
      ChampSegment.taille => choix.tailles,
      ChampSegment.tag => choix.tags,
      ChampSegment.entreprise || ChampSegment.poste => const [],
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final erreur = montrerErreur && !condition.complete
        ? (condition.champ.texteLibre
              ? l10n.texteConditionObligatoire
              : l10n.valeurObligatoire)
        : null;

    final champ = DropdownButtonFormField<ChampSegment>(
      initialValue: condition.champ,
      isExpanded: true,
      style: text.bodyMedium,
      decoration: InputDecoration(labelText: l10n.information),
      items: [
        for (final champ in ChampSegment.values)
          DropdownMenuItem(value: champ, child: Text(champ.libelle(l10n))),
      ],
      // Les valeurs d’un champ n’ont pas de sens pour un autre.
      onChanged: (c) {
        if (c != condition.champ) {
          onChanger(Condition(cle: condition.cle, champ: c!));
        }
      },
    );
    final valeurs = condition.champ.texteLibre
        ? TextFormField(
            key: ValueKey(condition.champ),
            initialValue: condition.valeurs.firstOrNull,
            decoration: InputDecoration(
              labelText: l10n.contient,
              errorText: erreur,
            ),
            onChanged: (v) => onChanger(
              condition.avecValeurs([if (v.trim().isNotEmpty) v.trim()]),
            ),
          )
        : _ChoixValeurs(
            // Une valeur choisie reste visible même si plus aucun contact ne
            // l’a.
            connues: {..._valeursConnues(), ...condition.valeurs}.toList(),
            choisies: condition.valeurs,
            erreur: erreur,
            onChanger: (v) => onChanger(condition.avecValeurs(v)),
          );
    final retirer = IconButton(
      tooltip: l10n.retirerCondition,
      onPressed: onRetirer,
      icon: const Icon(Icons.close),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Espace.s,
          Espace.m,
          Espace.xxs,
          Espace.m,
        ),
        child: LayoutBuilder(
          builder: (context, contraintes) => contraintes.maxWidth >= 480
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: champ),
                    const SizedBox(width: Espace.s),
                    Expanded(flex: 3, child: valeurs),
                    retirer,
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: Espace.m,
                        children: [champ, valeurs],
                      ),
                    ),
                    retirer,
                  ],
                ),
        ),
      ),
    );
  }
}

/// Champ qui ouvre une liste à cocher.
class _ChoixValeurs extends StatelessWidget {
  const _ChoixValeurs({
    required this.connues,
    required this.choisies,
    required this.erreur,
    required this.onChanger,
  });

  final List<String> connues;
  final List<String> choisies;
  final String? erreur;
  final ValueChanged<List<String>> onChanger;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MenuAnchor(
      // Fermer le menu ne doit pas activer ce qui se trouve dessous.
      consumeOutsideTap: true,
      menuChildren: [
        for (final valeur in connues)
          CheckboxMenuButton(
            value: choisies.contains(valeur),
            // Le menu reste ouvert pour en cocher plusieurs.
            closeOnActivate: false,
            onChanged: (oui) => onChanger([
              for (final v in connues)
                if (v == valeur ? oui! : choisies.contains(v)) v,
            ]),
            child: Text(valeur),
          ),
      ],
      builder: (context, menu, _) => InkWell(
        borderRadius: BorderRadius.circular(Rayon.champ),
        onTap: () => menu.isOpen ? menu.close() : menu.open(),
        child: InputDecorator(
          isEmpty: choisies.isEmpty,
          decoration: InputDecoration(
            labelText: l10n.estLUnDe,
            errorText: erreur,
            suffixIcon: const Icon(Icons.arrow_drop_down),
          ),
          child: choisies.isEmpty
              ? null
              : Text(
                  choisies.join(', '),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
        ),
      ),
    );
  }
}
