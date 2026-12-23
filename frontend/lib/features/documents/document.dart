import 'package:flutter/foundation.dart';

/// Document confidentiel : il ne part jamais par e-mail, il se lit sur le
/// portail sécurisé.
@immutable
class Document {
  const Document({
    required this.id,
    required this.reference,
    required this.nom,
    required this.fichier,
    required this.taille,
    required this.ajouteLe,
    required this.url,
    this.expireLe,
    this.lecteurs = 0,
    this.destinataires = 0,
  });

  final String id;

  /// Ce qui le désigne dans un message.
  final String reference;
  final String nom;

  /// Nom du fichier d’origine.
  final String fichier;

  /// En octets.
  final int taille;
  final DateTime ajouteLe;

  /// Adresse sur le portail. Elle ne donne aucun accès à elle seule.
  final String url;

  /// Null : toujours disponible.
  final DateTime? expireLe;
  final int lecteurs;
  final int destinataires;

  bool get expire => expireLe?.isBefore(DateTime.now()) ?? false;
}

typedef Consultation = ({
  String contactId,
  String nom,
  String email,
  DateTime date,
});

typedef PageConsultations = ({List<Consultation> consultations, int total});
