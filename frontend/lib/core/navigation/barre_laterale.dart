import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../brand/blast_logo.dart';
import '../theme/brand_colors.dart';
import '../theme/tokens.dart';
import 'section.dart';

/// Barre latérale sombre, comme l’espace interne du site.
class BarreLaterale extends StatelessWidget {
  const BarreLaterale({
    super.key,
    required this.sections,
    required this.active,
    required this.etendue,
    required this.onOuvrir,
  });

  /// Celles que la personne connectée peut ouvrir.
  final List<Section> sections;
  final Section active;

  /// Avec les libellés ; sinon les icônes seules, avec une info-bulle.
  final bool etendue;
  final ValueChanged<Section> onOuvrir;

  @override
  Widget build(BuildContext context) {
    Widget entree(Section section) => _Entree(
      section: section,
      active: section == active,
      etendue: etendue,
      onTap: () => onOuvrir(section),
    );

    return Material(
      color: BrandColors.encre,
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: etendue ? 248 : 72,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Espace.m,
                  vertical: Espace.l,
                ),
                child: Align(
                  alignment: etendue ? Alignment.centerLeft : Alignment.center,
                  child: etendue
                      ? const BlastLogo(hauteur: 36, surSombre: true)
                      : const BlastLogo.icone(hauteur: 36),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: Espace.s),
                  children: [
                    for (final section in sections)
                      if (section != Section.parametres) entree(section),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(Espace.s),
                child: entree(Section.parametres),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Entree extends StatelessWidget {
  const _Entree({
    required this.section,
    required this.active,
    required this.etendue,
    required this.onTap,
  });

  final Section section;
  final bool active;
  final bool etendue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final libelle = section.libelle(AppLocalizations.of(context));
    final couleur = active
        ? BrandColors.blanc
        : BrandColors.blanc.withValues(alpha: 0.85);
    final icone = Icon(
      active ? section.iconeActive : section.icone,
      color: couleur,
    );
    const rayon = BorderRadius.all(Radius.circular(Rayon.champ));

    final bouton = Padding(
      padding: const EdgeInsets.only(bottom: Espace.xxs),
      child: Semantics(
        button: true,
        selected: active,
        child: Material(
          color: active
              ? BrandColors.blanc.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: rayon,
          child: InkWell(
            onTap: onTap,
            borderRadius: rayon,
            hoverColor: BrandColors.blanc.withValues(alpha: 0.08),
            focusColor: BrandColors.blanc.withValues(alpha: 0.24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: etendue
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Espace.s),
                      child: Row(
                        children: [
                          icone,
                          const SizedBox(width: Espace.s),
                          Expanded(
                            child: Text(
                              libelle,
                              style: Theme.of(context).textTheme.labelLarge!
                                  .copyWith(color: couleur),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Center(child: icone),
            ),
          ),
        ),
      ),
    );
    return etendue ? bouton : Tooltip(message: libelle, child: bouton);
  }
}
