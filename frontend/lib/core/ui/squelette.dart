import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../theme/brand_colors.dart';
import '../theme/tokens.dart';
import 'etat_erreur.dart';

/// Contenu chargé, précédé de son squelette, ou d’un message en cas d’échec.
class Chargement<T extends Object> extends StatelessWidget {
  const Chargement(
    this.valeur, {
    super.key,
    required this.squelette,
    required this.onReessayer,
    required this.contenu,
    this.absent,
  });

  final AsyncValue<T?> valeur;
  final Widget squelette;
  final VoidCallback onReessayer;
  final Widget Function(T valeur) contenu;

  /// Affiché quand l’élément demandé n’existe pas.
  final Widget? absent;

  @override
  Widget build(BuildContext context) => FonduSquelette(
    enAttente: valeur.value == null && valeur.isLoading,
    squelette: squelette,
    child: switch (valeur) {
      AsyncValue(:final value?) => contenu(value),
      AsyncValue(isLoading: true) => const SizedBox.shrink(),
      AsyncValue(hasError: false) when absent != null => absent!,
      _ => EtatErreur(onReessayer: onReessayer),
    },
  );
}

/// Passe en fondu du squelette au contenu.
class FonduSquelette extends StatefulWidget {
  const FonduSquelette({
    super.key,
    required this.enAttente,
    required this.squelette,
    required this.child,
  });

  final bool enAttente;
  final Widget squelette;
  final Widget child;

  @override
  State<FonduSquelette> createState() => _FonduSqueletteState();
}

class _FonduSqueletteState extends State<FonduSquelette>
    with SingleTickerProviderStateMixin {
  late final AnimationController _arrivee;

  @override
  void initState() {
    super.initState();
    _arrivee =
        AnimationController(
          vsync: this,
          duration: Mouvement.normal,
          value: widget.enAttente ? 0 : 1,
        )..addStatusListener((etat) {
          if (etat.isCompleted) setState(() {});
        });
  }

  @override
  void didUpdateWidget(FonduSquelette ancien) {
    super.didUpdateWidget(ancien);
    if (ancien.enAttente == widget.enAttente) return;
    if (widget.enAttente) {
      _arrivee.value = 0;
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _arrivee.value = 1;
    } else {
      _arrivee.forward();
    }
  }

  @override
  void dispose() {
    _arrivee.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.enAttente) return Squelette(child: widget.squelette);
    return SizedBox(
      width: double.infinity,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          FadeTransition(opacity: _arrivee, child: widget.child),
          if (!_arrivee.isCompleted)
            Positioned.fill(
              child: IgnorePointer(
                child: FadeTransition(
                  opacity: ReverseAnimation(_arrivee),
                  child: Squelette(child: widget.squelette),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Fait passer un reflet sur des blocs gris qui tiennent la place du contenu.
class Squelette extends StatefulWidget {
  const Squelette({super.key, required this.child});

  final Widget child;

  @override
  State<Squelette> createState() => _SqueletteState();
}

class _SqueletteState extends State<Squelette>
    with SingleTickerProviderStateMixin {
  late final _reflet = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _reflet.stop();
    } else if (!_reflet.isAnimating) {
      _reflet.repeat();
    }
  }

  @override
  void dispose() {
    _reflet.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).chargement,
    child: ExcludeSemantics(
      child: SingleChildScrollView(
        primary: false,
        physics: const NeverScrollableScrollPhysics(),
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _reflet,
            builder: (_, blocs) => ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (cadre) => LinearGradient(
                begin: Alignment(-3 + 4 * _reflet.value, -0.2),
                end: Alignment(-1 + 4 * _reflet.value, 0.2),
                colors: [
                  BrandColors.blanc.withValues(alpha: 0),
                  BrandColors.blanc.withValues(alpha: 0.6),
                  BrandColors.blanc.withValues(alpha: 0),
                ],
              ).createShader(cadre),
              child: blocs,
            ),
            child: widget.child,
          ),
        ),
      ),
    ),
  );
}

/// Bloc gris à la place d’un texte ou d’une image. Sans largeur, il prend
/// toute la place.
class Bloc extends StatelessWidget {
  const Bloc({
    super.key,
    this.largeur,
    this.hauteur = 14,
    this.rayon = Rayon.petit,
  });

  const Bloc.rond(double taille, {super.key})
    : largeur = taille,
      hauteur = taille,
      rayon = taille / 2;

  final double? largeur;
  final double hauteur;
  final double rayon;

  @override
  Widget build(BuildContext context) => Container(
    width: largeur,
    height: hauteur,
    decoration: BoxDecoration(
      color: Color.alphaBlend(
        BrandColors.encre.withValues(alpha: 0.09),
        BrandColors.blanc,
      ),
      borderRadius: BorderRadius.circular(rayon),
    ),
  );
}

/// À la place d’une liste de CarteListe ou de cartes semblables.
class SqueletteCartes extends StatelessWidget {
  const SqueletteCartes({
    super.key,
    this.nombre = 5,
    this.ecart = Espace.s,
    this.marge = EdgeInsets.zero,
  });

  final int nombre;
  final double ecart;
  final EdgeInsets marge;

  @override
  Widget build(BuildContext context) => _Cadre(
    marge: marge,
    largeur: 880,
    child: Column(
      spacing: ecart,
      children: [
        for (var i = 0; i < nombre; i++)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Espace.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Espace.s,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Bloc(largeur: i.isEven ? 180 : 140, hauteur: 18),
                      const Bloc(largeur: 64, hauteur: 22, rayon: 11),
                    ],
                  ),
                  Bloc(largeur: i.isEven ? 220 : 190),
                  const Bloc(largeur: 120),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

/// À la place de lignes séparées par des traits.
class SqueletteLignes extends StatelessWidget {
  const SqueletteLignes({
    super.key,
    this.nombre = 8,
    this.avatar = false,
    this.marge = EdgeInsets.zero,
    this.largeur = double.infinity,
  });

  final int nombre;
  final bool avatar;
  final EdgeInsets marge;
  final double largeur;

  @override
  Widget build(BuildContext context) => _Cadre(
    marge: marge,
    largeur: largeur,
    child: Column(
      children: [
        for (var i = 0; i < nombre; i++) ...[
          if (i > 0) const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Espace.s),
            child: Row(
              spacing: Espace.s,
              children: [
                if (avatar) const Bloc.rond(40),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: Espace.xs,
                    children: [
                      Bloc(largeur: i.isEven ? 130 : 160, hauteur: 16),
                      Bloc(largeur: i.isEven ? 170 : 140, hauteur: 12),
                    ],
                  ),
                ),
                const Bloc(largeur: 56, hauteur: 22, rayon: 11),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

/// À la place d’une carte avec un titre et des informations.
class SqueletteInfos extends StatelessWidget {
  const SqueletteInfos({super.key, this.lignes = 4});

  final int lignes;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(Espace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Espace.m,
        children: [
          const Bloc(largeur: 128, hauteur: 18),
          for (var i = 0; i < lignes; i++)
            Row(
              children: [
                const SizedBox(
                  width: 128,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Bloc(largeur: 72, hauteur: 12),
                  ),
                ),
                Bloc(largeur: i.isEven ? 120 : 88, hauteur: 12),
              ],
            ),
        ],
      ),
    ),
  );
}

/// À la place d’une fiche de contact.
class SqueletteFiche extends StatelessWidget {
  const SqueletteFiche({super.key});

  @override
  Widget build(BuildContext context) => const _Cadre(
    marge: EdgeInsets.all(Espace.m),
    largeur: Largeur.texte,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espace.s,
      children: [
        Row(
          spacing: Espace.m,
          children: [
            Bloc.rond(56),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Espace.xs,
                children: [
                  Bloc(largeur: 160, hauteur: 20),
                  Bloc(largeur: 120),
                  Bloc(largeur: 56, hauteur: 22, rayon: 11),
                ],
              ),
            ),
          ],
        ),
        SqueletteInfos(lignes: 5),
        SqueletteInfos(lignes: 3),
        SqueletteInfos(lignes: 2),
      ],
    ),
  );
}

/// À la place d’un formulaire.
class SqueletteFormulaire extends StatelessWidget {
  const SqueletteFormulaire({super.key});

  @override
  Widget build(BuildContext context) => const _Cadre(
    marge: EdgeInsets.all(Espace.m),
    largeur: Largeur.texte,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espace.m,
      children: [
        Bloc(hauteur: 52, rayon: Rayon.champ),
        Bloc(hauteur: 52, rayon: Rayon.champ),
        Align(alignment: Alignment.centerLeft, child: Bloc(largeur: 140)),
        Bloc(hauteur: 200, rayon: Rayon.champ),
      ],
    ),
  );
}

class _Cadre extends StatelessWidget {
  const _Cadre({
    required this.marge,
    required this.largeur,
    required this.child,
  });

  final EdgeInsets marge;
  final double largeur;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: marge,
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: largeur),
        child: child,
      ),
    ),
  );
}
