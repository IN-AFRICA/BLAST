import 'package:flutter/painting.dart';

/// Couleurs de l’identité IN AFRICA, reprises du site (ui/src/styles/index.css).
///
/// Cobalt et cuivre, les deux minerais de Lubumbashi. L’encre sert au texte,
/// le ciel et la brume aux surfaces claires. Le site n’a pas de mode sombre :
/// Blast non plus pour l’instant.
abstract final class BrandColors {
  /// Bleu du logo : actions principales, liens, focus.
  static const cobalt = Color(0xFF004AAD);

  /// Cobalt au survol ou appuyé.
  static const cobaltFonce = Color(0xFF003680);

  /// Accent et alerte : champ invalide, retard, sujet bloqué.
  static const cuivre = Color(0xFFB4571F);
  static const cuivreClair = Color(0xFFF0A876);

  /// Texte, et fond de la barre latérale de l’espace interne.
  static const encre = Color(0xFF041428);

  /// Surfaces claires : la brume pour les cartes et les boutons secondaires,
  /// le ciel pour leur survol et les mises en avant.
  static const ciel = Color(0xFFCFE6F8);
  static const brume = Color(0xFFEEF6FC);

  static const blanc = Color(0xFFFFFFFF);

  /// Vert du site (bouton WhatsApp), foncé pour garder un texte blanc lisible.
  /// Ici pour les succès : campagne envoyée, adresse vérifiée.
  static const succes = Color(0xFF0D8541);

  // Nuances de l’encre utilisées sur le site.

  /// Texte secondaire (text-encre/75).
  static final encreDouce = encre.withValues(alpha: 0.75);

  /// Texte indicatif d’un champ (placeholder, encre 65 %).
  static final encreIndice = encre.withValues(alpha: 0.65);

  /// Bordure d’un champ (encre 45 %).
  static final encreBordure = encre.withValues(alpha: 0.45);

  /// Séparateurs de listes (divide-encre/15).
  static final encreTrait = encre.withValues(alpha: 0.15);

  /// Bord des barres du bas : plus visible qu’un séparateur (encre 25 %).
  static final encreBarre = encre.withValues(alpha: 0.25);
}
