import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/squelette.dart';
import '../../l10n/app_localizations.dart';
import 'blocs/bloc_message.dart';
import 'blocs/rendu_bloc.dart';
import 'modeles_repository.dart';

/// Point de départ d’un nouveau modèle : une page vide, un message de la
/// bibliothèque ou la copie d’un modèle.
class BibliothequePage extends ConsumerWidget {
  const BibliothequePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final copies = ref.watch(modelesProvider).value ?? const [];

    Widget vignette(String depart, String nom, Widget apercu) => _Vignette(
      nom: nom,
      apercu: apercu,
      onTap: () => context.go(Routes.modeleDepuis(depart)),
    );

    return Scaffold(
      appBar: AppBar(titleSpacing: 0, title: Text(l10n.nouveauModele)),
      body: Chargement(
        ref.watch(bibliothequeProvider),
        squelette: const _SqueletteGrille(),
        onReessayer: () => ref.invalidate(bibliothequeProvider),
        contenu: (departs) => SingleChildScrollView(
          padding: const EdgeInsets.all(Espace.m),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Grille([
                    vignette(
                      DepartModele.vide,
                      l10n.messageVide,
                      const _Icone(Icons.add),
                    ),
                    for (final d in departs)
                      vignette(d.cle, d.nom, _Miniature(d.blocs)),
                    vignette(
                      DepartModele.html,
                      l10n.messageHtml,
                      const _Icone(Icons.code),
                    ),
                  ]),
                  if (copies.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.only(
                        top: Espace.l,
                        bottom: Espace.s,
                      ),
                      child: Text(
                        l10n.copierModele,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    _Grille([
                      for (final m in copies)
                        vignette(
                          DepartModele.copie(m.id),
                          m.nom,
                          switch (m.blocs) {
                            final blocs? => _Miniature(blocs),
                            null => const _Icone(Icons.code),
                          },
                        ),
                    ]),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Grille extends StatelessWidget {
  const _Grille(this.vignettes);

  final List<Widget> vignettes;

  @override
  Widget build(BuildContext context) => GridView(
    shrinkWrap: true,
    primary: false,
    physics: const NeverScrollableScrollPhysics(),
    padding: EdgeInsets.zero,
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 260,
      mainAxisExtent: 224,
      mainAxisSpacing: Espace.s,
      crossAxisSpacing: Espace.s,
    ),
    children: vignettes,
  );
}

class _Vignette extends StatelessWidget {
  const _Vignette({
    required this.nom,
    required this.apercu,
    required this.onTap,
  });

  final String nom;
  final Widget apercu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: nom,
    excludeSemantics: true,
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: IgnorePointer(child: apercu)),
            Padding(
              padding: const EdgeInsets.all(Espace.s),
              child: Text(
                nom,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Icone extends StatelessWidget {
  const _Icone(this.icone);

  final IconData icone;

  @override
  Widget build(BuildContext context) =>
      Center(child: Icon(icone, size: 36, color: BrandColors.cobalt));
}

/// Le haut du message, en petit.
class _Miniature extends StatelessWidget {
  const _Miniature(this.blocs);

  final List<BlocMessage> blocs;

  static const _largeur = 420.0;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Espace.s, Espace.s, Espace.s, 0),
    child: ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(Rayon.petit),
      ),
      child: ColoredBox(
        color: BrandColors.blanc,
        child: FittedBox(
          fit: BoxFit.fitWidth,
          alignment: Alignment.topCenter,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: _largeur,
            child: Padding(
              padding: const EdgeInsets.all(Espace.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Espace.m,
                // La suite ne se verrait pas.
                children: [for (final b in blocs.take(6)) RenduBloc(b)],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _SqueletteGrille extends StatelessWidget {
  const _SqueletteGrille();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Espace.m),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: _Grille([
          for (var i = 0; i < 6; i++)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(Espace.s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Espace.s,
                  children: [
                    Expanded(child: Bloc(hauteur: double.infinity)),
                    Bloc(largeur: 96),
                  ],
                ),
              ),
            ),
        ]),
      ),
    ),
  );
}
