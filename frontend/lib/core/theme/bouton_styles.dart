import 'package:flutter/material.dart';

import 'brand_colors.dart';
import 'tokens.dart';

/// Variantes de boutons du site, en plus des boutons du thème :
///
/// | Variante | Widget | Site |
/// | --- | --- | --- |
/// | Principal | FilledButton | bg-cobalt, texte blanc |
/// | Secondaire | FilledButton.tonal | bg-brume, texte cobalt, survol ciel |
/// | Sur un encadré brume | ElevatedButton | bg-white, texte cobalt |
/// | Contour | OutlinedButton | bordure encre |
/// | Discret | TextButton | texte cobalt |
/// | Danger | FilledButton + BoutonStyles.danger | bg-cuivre (confirmer une suppression) |
/// | Lien danger | TextButton + BoutonStyles.lienDanger | « Supprimer » en cuivre |
/// | Sur fond sombre | FilledButton + BoutonStyles.surSombre | barre latérale encre |
///
/// Exemple : `FilledButton(style: BoutonStyles.danger, …)`, et pour la taille
/// `FilledButton(style: BoutonStyles.taille(TailleBouton.petit), …)`.
abstract final class BoutonStyles {
  static final danger = FilledButton.styleFrom(
    backgroundColor: BrandColors.cuivre,
    foregroundColor: BrandColors.blanc,
  );

  static final lienDanger = TextButton.styleFrom(
    foregroundColor: BrandColors.cuivre,
  );

  static final surSombre = FilledButton.styleFrom(
    backgroundColor: BrandColors.blanc,
    foregroundColor: BrandColors.encre,
  );

  /// Bouton clair posé sur fond encre (texte blanc, fond translucide).
  static final discretSurSombre = TextButton.styleFrom(
    foregroundColor: BrandColors.blanc,
    backgroundColor: BrandColors.blanc.withValues(alpha: 0.12),
  );

  /// Hauteur et marges d’une taille de bouton ; à combiner avec `.merge`.
  static ButtonStyle taille(TailleBouton taille) => ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(0, taille.hauteur)),
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: taille.marge),
    ),
    textStyle: WidgetStatePropertyAll(
      // Le style remplace celui du thème : la police doit y être.
      TextStyle(
        fontFamily: 'Inter',
        fontSize: taille.texte,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
