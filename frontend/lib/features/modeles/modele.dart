import 'package:flutter/foundation.dart';

import 'blocs/bloc_message.dart';

/// Contenu d’un message, à réutiliser d’une campagne à l’autre.
@immutable
class Modele {
  const Modele({
    required this.id,
    required this.nom,
    required this.objet,
    this.html = '',
    this.blocs,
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

  /// Contenu composé par blocs, dont le serveur tire le HTML. Null pour un
  /// message écrit en HTML.
  final List<BlocMessage>? blocs;

  /// Donnée par le serveur.
  final DateTime? modifieLe;
}

/// Message de la bibliothèque, à adapter.
typedef Depart = ({
  String cle,
  String nom,
  String objet,
  List<BlocMessage> blocs,
});
