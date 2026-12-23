import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/fichiers.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../documents/dialogue_document.dart';
import '../../documents/documents_repository.dart';
import '../modeles_repository.dart';
import 'bloc_message.dart';
import 'champ_texte.dart';

/// Champs d’un bloc. À recréer quand le bloc choisi change.
class ReglagesBloc extends StatelessWidget {
  const ReglagesBloc({super.key, required this.bloc, required this.onChange});

  final BlocMessage bloc;
  final ValueChanged<BlocMessage> onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void changer(String champ, Object valeur) =>
        onChange(bloc.avec(champ, valeur));

    Widget texte(String champ, String libelle, {bool long = false}) =>
        ChampTexte(
          libelle: libelle,
          valeur: bloc.ecrire()[champ] as String,
          long: long,
          onChange: (v) => changer(champ, v),
        );
    Widget simple(String champ, String libelle, {TextInputType? clavier}) =>
        TextFormField(
          initialValue: bloc.ecrire()[champ] as String,
          keyboardType: clavier,
          autocorrect: clavier != TextInputType.url,
          onChanged: (v) => changer(champ, v.trim()),
          decoration: InputDecoration(labelText: libelle),
        );
    Widget choix<T extends Object>(
      String champ,
      T valeur,
      Map<T, Widget> options,
    ) => SegmentedButton<T>(
      expandedInsets: EdgeInsets.zero,
      showSelectedIcon: false,
      segments: [
        for (final MapEntry(:key, :value) in options.entries)
          ButtonSegment(value: key, label: value),
      ],
      selected: {valeur},
      onSelectionChanged: (v) => changer(champ, v.single),
    );

    final alignement = choix('alignement', bloc.alignement.name, {
      for (final (valeur, icone, nom) in [
        (Alignement.gauche, Icons.format_align_left, l10n.aGauche),
        (Alignement.centre, Icons.format_align_center, l10n.auCentre),
        (Alignement.droite, Icons.format_align_right, l10n.aDroite),
      ])
        valeur.name: Icon(icone, size: 20, semanticLabel: nom),
    });
    final image = _ChoixImage(
      image: bloc.image,
      onChange: (url) => changer('image', url),
    );
    late final lien = simple(
      'lien',
      l10n.adresseLien,
      clavier: TextInputType.url,
    );
    late final description = simple('description', l10n.descriptionImage);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espace.m,
      children: switch (bloc.type) {
        TypeBloc.titre => [
          texte('texte', l10n.titre),
          choix('niveau', bloc.niveau, {
            1: Text(l10n.grand),
            2: Text(l10n.moyen),
          }),
          alignement,
        ],
        TypeBloc.texte => [texte('texte', l10n.texte, long: true), alignement],
        TypeBloc.image => [
          image,
          description,
          lien,
          choix('largeur', bloc.largeur, {
            for (final part in [25, 50, 75, 100]) part: Text('$part %'),
          }),
          alignement,
        ],
        TypeBloc.duo => [
          image,
          description,
          texte('titre', l10n.titre),
          texte('texte', l10n.texte, long: true),
          choix('image_a_droite', bloc.imageADroite, {
            false: Text(l10n.imageAGauche),
            true: Text(l10n.imageADroite),
          }),
        ],
        TypeBloc.bouton => [texte('texte', l10n.texteBouton), lien, alignement],
        TypeBloc.document => [
          _ChoixDocument(
            reference: bloc.document,
            onChange: (reference) => changer('document', reference),
          ),
          texte('texte', l10n.texteBouton),
          alignement,
        ],
        TypeBloc.separateur => const [],
        TypeBloc.espace => [
          choix('hauteur', bloc.hauteur, {
            16: Text(l10n.petit),
            32: Text(l10n.moyen),
            48: Text(l10n.grand),
          }),
        ],
      },
    );
  }
}

class _ChoixImage extends ConsumerStatefulWidget {
  const _ChoixImage({required this.image, required this.onChange});

  final String image;
  final ValueChanged<String> onChange;

  @override
  ConsumerState<_ChoixImage> createState() => _ChoixImageState();
}

class _ChoixImageState extends ConsumerState<_ChoixImage> {
  bool _enCours = false;
  String? _erreur;

  Future<void> _choisir() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _erreur = null);
    try {
      final fichier = await ref.read(selecteurFichierProvider)(
        GenreFichier.image,
      );
      if (fichier == null || !mounted) return;
      setState(() => _enCours = true);
      final url = await ref
          .read(modelesRepositoryProvider)
          .ajouterImage(fichier);
      if (mounted) widget.onChange(url);
    } on FichierTropGros {
      _erreur = l10n.fichierTropLourd;
    } on Exception {
      _erreur = l10n.imageRefusee;
    }
    if (mounted) setState(() => _enCours = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espace.xs,
      children: [
        OutlinedButton.icon(
          onPressed: _enCours ? null : _choisir,
          icon: _enCours
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.image_outlined, size: 20),
          label: Text(
            widget.image.isEmpty ? l10n.choisirImage : l10n.changerImage,
          ),
        ),
        if (_erreur case final erreur?)
          Text(
            erreur,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}

class _ChoixDocument extends ConsumerWidget {
  const _ChoixDocument({required this.reference, required this.onChange});

  final String reference;
  final ValueChanged<String> onChange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final documents = ref.watch(documentsProvider).value ?? const [];
    final choisi = documents.any((d) => d.reference == reference);

    Future<void> ajouter() async {
      final ajoute = await editerDocument(context);
      if (ajoute == null || !context.mounted) return;
      ref.invalidate(documentsProvider);
      onChange(ajoute.reference);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espace.xs,
      children: [
        DropdownButtonFormField<String>(
          // Recréé quand un document vient d’être ajouté.
          key: ValueKey((documents.length, reference)),
          initialValue: choisi ? reference : null,
          isExpanded: true,
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(labelText: l10n.document),
          items: [
            for (final d in documents)
              DropdownMenuItem(
                value: d.reference,
                child: Text(d.nom, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) => onChange(v!),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: ajouter,
            icon: const Icon(Icons.add, size: 20),
            label: Text(l10n.ajouterDocument),
          ),
        ),
      ],
    );
  }
}
