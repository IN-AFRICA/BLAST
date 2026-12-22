import 'package:flutter/foundation.dart';

/// Contenu d’un message, à réutiliser d’une campagne à l’autre.
@immutable
class Modele {
  const Modele({
    required this.id,
    required this.nom,
    required this.objet,
    required this.html,
    this.modifieLe,
  });

  final String id;

  /// Nom interne, jamais montré aux destinataires.
  final String nom;
  final String objet;

  /// Corps du message, avec ses variables. Le serveur le nettoie par liste
  /// blanche, en tire la version texte et ajoute l’émetteur et le lien de
  /// désabonnement.
  final String html;

  /// Donnée par le serveur.
  final DateTime? modifieLe;
}
