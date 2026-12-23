import 'package:flutter/foundation.dart';

import '../modeles/modele.dart';
import '../segments/segment.dart';

enum EtatCampagne {
  brouillon,
  programmee,
  enCours,
  enPause,
  terminee,
  annulee;

  /// La liste des destinataires existe.
  bool get lancee => switch (this) {
    brouillon || programmee => false,
    _ => true,
  };
}

/// Résultats d’une campagne, ou de plusieurs additionnées.
@immutable
class Bilan {
  const Bilan({
    this.destinataires = 0,
    this.envoyes = 0,
    this.ignores = 0,
    this.rebonds = 0,
    this.ouverts = 0,
    this.cliques = 0,
    this.desabonnes = 0,
    this.plaintes = 0,
  });

  final int destinataires;

  /// Messages partis, rebonds compris.
  final int envoyes;

  /// Devenus injoignables entre le lancement et leur lot.
  final int ignores;
  final int rebonds;
  final int ouverts;
  final int cliques;
  final int desabonnes;
  final int plaintes;

  int get traites => envoyes + ignores;
  int get remis => envoyes - rebonds;

  /// Part des messages remis, ou null si aucun ne l’est encore.
  double? tauxDe(int nombre) => remis == 0 ? null : nombre / remis;

  double? get tauxRebond => envoyes == 0 ? null : rebonds / envoyes;

  Bilan operator +(Bilan autre) => Bilan(
    destinataires: destinataires + autre.destinataires,
    envoyes: envoyes + autre.envoyes,
    ignores: ignores + autre.ignores,
    rebonds: rebonds + autre.rebonds,
    ouverts: ouverts + autre.ouverts,
    cliques: cliques + autre.cliques,
    desabonnes: desabonnes + autre.desabonnes,
    plaintes: plaintes + autre.plaintes,
  );
}

@immutable
class Campagne {
  const Campagne({
    required this.id,
    required this.nom,
    required this.modeleId,
    this.segmentId,
    this.parLot = 500,
    this.pauseMinutes = 10,
    this.parHeure = 0,
    this.etat = EtatCampagne.brouillon,
    this.message,
    this.segmentNom,
    this.audience,
    this.testeeLe,
    this.programmeePour,
    this.lanceeLe,
    this.termineeLe,
    this.bilan = const Bilan(),
  });

  final String id;

  /// Nom interne, jamais montré aux destinataires.
  final String nom;
  final String modeleId;

  /// Null : tous les contacts.
  final String? segmentId;

  /// Messages envoyés d’un coup, puis pause avant le lot suivant.
  final int parLot;
  final int pauseMinutes;

  /// Limite de l’hébergeur. 0 : aucune.
  final int parHeure;
  final EtatCampagne etat;

  /// Le modèle choisi ; figé dès que la campagne est lancée ou programmée. Null
  /// s’il a été supprimé.
  final Modele? message;

  /// Null pour tous les contacts, ou si le segment a été supprimé.
  final String? segmentNom;

  /// Avant le lancement seulement, et null si le segment a été supprimé.
  final Audience? audience;

  final DateTime? testeeLe;
  final DateTime? programmeePour;
  final DateTime? lanceeLe;

  /// Fin ou annulation.
  final DateTime? termineeLe;
  final Bilan bilan;

  /// Un test a été envoyé avec le contenu actuel.
  bool get testee {
    final test = testeeLe;
    final modifie = message?.modifieLe;
    return test != null && (modifie == null || !modifie.isAfter(test));
  }

  bool get prete => message != null && (audience?.joignables ?? 0) > 0;
}

/// Où en est le message d’un destinataire.
enum EtatEnvoi {
  enAttente,
  envoye,

  /// Refusé plusieurs fois par le serveur mail, sans que l’adresse soit fausse.
  echec,
  rebond,
  ignore,
  annule,
}

/// Un destinataire de la liste figée au lancement.
@immutable
class Envoi {
  const Envoi({
    required this.contactId,
    required this.nom,
    required this.email,
    this.etat = EtatEnvoi.enAttente,
    this.ouvert = false,
    this.clique = false,
    this.desabonne = false,
    this.plainte = false,
  });

  final String contactId;
  final String nom;
  final String email;
  final EtatEnvoi etat;
  final bool ouvert;
  final bool clique;
  final bool desabonne;
  final bool plainte;
}

typedef PageEnvois = ({List<Envoi> envois, int total});
