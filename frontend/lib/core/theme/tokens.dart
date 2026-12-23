import 'package:flutter/animation.dart';

/// Jetons de l’identité IN AFRICA : espacements, rayons, tailles, mouvements.
///
/// Repris des classes Tailwind du site (gap-2, px-6, mt-8, rounded-[24px]…).
/// Utiliser ces valeurs plutôt que des nombres écrits à la main.

/// Espacements, par pas de 4 (gap-1 = 4, gap-2 = 8, px-6 = 24, mt-8 = 32).
abstract final class Espace {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const s = 12.0;
  static const m = 16.0;
  static const l = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
  static const xxxl = 64.0;

  /// Marge latérale d’un écran : 16 sur téléphone, 32 au delà.
  static const gouttiereMobile = 16.0;
  static const gouttiereLarge = 32.0;
}

/// Rayons des coins.
abstract final class Rayon {
  /// Info-bulles, cases à cocher.
  static const petit = 8.0;

  /// Champs, menus, messages (rounded-xl).
  static const champ = 12.0;

  /// Images (rounded-[20px]).
  static const image = 20.0;

  /// Cartes et encadrés (rounded-[24px]).
  static const carte = 24.0;

  /// Boîtes de dialogue et feuilles du bas.
  static const fenetre = 28.0;

  /// Boutons, étiquettes, puces : en pilule (rounded-full), via StadiumBorder.
}

/// Épaisseur des séparateurs et du bord des barres.
const traitFin = 0.5;

/// Hauteur des boutons (h-10, h-12, h-13).
enum TailleBouton {
  petit(40, 16, 14),
  normal(48, 24, 16),
  grand(52, 28, 17);

  const TailleBouton(this.hauteur, this.marge, this.texte);
  final double hauteur;
  final double marge;
  final double texte;
}

/// Mouvements : sobres, et coupés quand le système demande moins d’animations
/// (MediaQuery.disableAnimationsOf).
abstract final class Mouvement {
  /// Changement de couleur au survol (transition-colors).
  static const rapide = Duration(milliseconds: 150);

  /// Apparition d’un élément.
  static const normal = Duration(milliseconds: 250);

  /// Déplacement d’éléments dans une liste filtrée.
  static const lent = Duration(milliseconds: 400);

  /// Courbe de sortie du site, cubic-bezier(0.22, 1, 0.36, 1).
  static const courbe = Cubic(0.22, 1, 0.36, 1);
}

/// Largeurs d’écran (sm, md, lg, xl de Tailwind).
abstract final class Largeur {
  static const tablette = 640.0;
  static const moyen = 768.0;
  static const bureau = 1024.0;
  static const large = 1280.0;

  /// Largeur maximale d’un texte lisible (max-w-[65ch] à peu près).
  static const texte = 680.0;
}

/// Opacité d’un élément désactivé (disabled:opacity-60).
const opaciteDesactive = 0.6;
