import 'package:flutter/material.dart';

import '../../../core/theme/brand_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import 'bloc_message.dart';
import 'texte_enrichi.dart';

/// Un bloc tel qu’il sera dans le message, ou l’indication de ce qui manque.
class RenduBloc extends StatelessWidget {
  const RenduBloc(this.bloc, {super.key});

  final BlocMessage bloc;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (bloc.type) {
      TypeBloc.titre => _Texte(
        bloc.texte,
        indication: l10n.titre,
        taille: bloc.niveau == 1 ? 28 : 20,
        alignement: bloc.alignement,
      ),
      TypeBloc.texte => _Paragraphes(
        bloc.texte,
        indication: l10n.votreTexte,
        alignement: bloc.alignement,
      ),
      TypeBloc.image => Align(
        alignment: bloc.alignement.place,
        child: FractionallySizedBox(
          widthFactor: bloc.largeur / 100,
          child: _Image(bloc.image),
        ),
      ),
      TypeBloc.duo => _Duo(bloc),
      TypeBloc.bouton => _Bouton(bloc, indication: l10n.bouton),
      TypeBloc.document => _Bouton(
        bloc,
        indication: l10n.ouvrirDocument,
        icone: Icons.lock_outline,
      ),
      TypeBloc.separateur => const Padding(
        padding: EdgeInsets.symmetric(vertical: Espace.xs),
        child: Divider(thickness: 1),
      ),
      TypeBloc.espace => SizedBox(height: bloc.hauteur.toDouble()),
    };
  }
}

extension AlignementRendu on Alignement {
  Alignment get place => switch (this) {
    Alignement.gauche => Alignment.centerLeft,
    Alignement.centre => Alignment.center,
    Alignement.droite => Alignment.centerRight,
  };

  TextAlign get texte => switch (this) {
    Alignement.gauche => TextAlign.left,
    Alignement.centre => TextAlign.center,
    Alignement.droite => TextAlign.right,
  };
}

class _Texte extends StatelessWidget {
  const _Texte(
    this.texte, {
    required this.indication,
    required this.taille,
    this.alignement = Alignement.gauche,
  });

  final String texte;
  final String indication;
  final double taille;
  final Alignement alignement;

  @override
  Widget build(BuildContext context) {
    final vide = texte.trim().isEmpty;
    return SizedBox(
      width: double.infinity,
      child: Text.rich(
        TextSpan(children: enrichir(vide ? indication : texte)),
        textAlign: alignement.texte,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: taille,
          height: 1.25,
          fontWeight: FontWeight.w700,
          color: vide ? BrandColors.encreIndice : BrandColors.encre,
        ),
      ),
    );
  }
}

class _Paragraphes extends StatelessWidget {
  const _Paragraphes(
    this.texte, {
    required this.indication,
    this.alignement = Alignement.gauche,
  });

  final String texte;
  final String indication;
  final Alignement alignement;

  @override
  Widget build(BuildContext context) {
    final vide = texte.trim().isEmpty;
    final style = TextStyle(
      fontFamily: 'Inter',
      fontSize: 16,
      height: 1.5,
      color: vide ? BrandColors.encreIndice : BrandColors.encre,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final ligne in (vide ? indication : texte.trim()).split('\n'))
          if (ligne.startsWith('- '))
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: Espace.l,
                  child: Text('•', textAlign: TextAlign.center, style: style),
                ),
                Expanded(
                  child: Text.rich(
                    TextSpan(children: enrichir(ligne.substring(2))),
                    style: style,
                  ),
                ),
              ],
            )
          else if (ligne.trim().isEmpty)
            const SizedBox(height: Espace.m)
          else
            Text.rich(
              TextSpan(children: enrichir(ligne)),
              textAlign: alignement.texte,
              style: style,
            ),
      ],
    );
  }
}

class _Image extends StatelessWidget {
  const _Image(this.url);

  final String url;

  @override
  Widget build(BuildContext context) {
    final vide = AspectRatio(
      aspectRatio: 16 / 9,
      child: ColoredBox(
        color: BrandColors.brume,
        child: Center(
          child: Icon(Icons.image_outlined, color: BrandColors.encreIndice),
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(Rayon.champ),
      child: url.isEmpty
          ? vide
          : Image.network(
              url,
              fit: BoxFit.fitWidth,
              errorBuilder: (_, _, _) => vide,
              frameBuilder: (_, image, trame, directe) =>
                  trame == null && !directe ? vide : image,
            ),
    );
  }
}

class _Duo extends StatelessWidget {
  const _Duo(this.bloc);

  final BlocMessage bloc;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colonnes = [
      Expanded(flex: 4, child: _Image(bloc.image)),
      Expanded(
        flex: 6,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Espace.xs,
          children: [
            _Texte(bloc.titre, indication: l10n.titre, taille: 18),
            _Paragraphes(bloc.texte, indication: l10n.votreTexte),
          ],
        ),
      ),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Espace.m,
      children: bloc.imageADroite ? colonnes.reversed.toList() : colonnes,
    );
  }
}

class _Bouton extends StatelessWidget {
  const _Bouton(this.bloc, {required this.indication, this.icone});

  final BlocMessage bloc;
  final String indication;
  final IconData? icone;

  @override
  Widget build(BuildContext context) => Align(
    alignment: bloc.alignement.place,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: Espace.s),
      decoration: const ShapeDecoration(
        color: BrandColors.cobalt,
        shape: StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Espace.xs,
        children: [
          if (icone case final icone?)
            Icon(icone, size: 18, color: BrandColors.blanc),
          Flexible(
            child: Text(
              bloc.texte.trim().isEmpty ? indication : bloc.texte,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                height: 1.5,
                fontWeight: FontWeight.w600,
                color: BrandColors.blanc,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
