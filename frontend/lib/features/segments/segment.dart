import 'package:flutter/foundation.dart';

/// Information d’un contact sur laquelle porte une condition.
enum ChampSegment {
  secteur,
  ville,
  province,
  pays,
  categorie,
  taille,
  tag,
  entreprise(texteLibre: true),
  poste(texteLibre: true);

  const ChampSegment({this.texteLibre = false});

  /// On cherche un morceau de texte ; sinon, on choisit parmi des valeurs.
  final bool texteLibre;
}

/// Comment se combinent les règles d’un groupe.
enum Liaison {
  /// ET : toutes les règles.
  toutes,

  /// OU : au moins une règle.
  auMoinsUne,

  /// SAUF : aucune des règles.
  aucune,
}

/// Règle d’un segment : une condition, ou un groupe de règles imbriquées.
@immutable
sealed class Regle {
  Regle({Object? cle}) : cle = cle ?? Object();

  /// Identité dans l’éditeur, gardée d’une modification à l’autre.
  final Object cle;

  /// Faux tant qu’il manque une valeur.
  bool get complete;
}

/// Vraie si le contact a l’une des [valeurs], ou si le champ contient ce texte
/// pour un champ libre.
class Condition extends Regle {
  Condition({
    super.cle,
    this.champ = ChampSegment.secteur,
    this.valeurs = const [],
  });

  final ChampSegment champ;
  final List<String> valeurs;

  @override
  bool get complete => valeurs.isNotEmpty;

  Condition avecValeurs(List<String> valeurs) =>
      Condition(cle: cle, champ: champ, valeurs: valeurs);
}

class Groupe extends Regle {
  Groupe({super.cle, this.liaison = Liaison.toutes, required this.regles});

  final Liaison liaison;
  final List<Regle> regles;

  @override
  bool get complete => regles.isNotEmpty && regles.every((r) => r.complete);

  Groupe avec({Liaison? liaison, List<Regle>? regles}) => Groupe(
    cle: cle,
    liaison: liaison ?? this.liaison,
    regles: regles ?? this.regles,
  );
}

/// Taille d’un segment. Seuls les contacts joignables, actifs et avec un
/// consentement, recevront une campagne.
typedef Audience = ({int total, int joignables});

@immutable
class Segment {
  const Segment({
    required this.id,
    required this.nom,
    required this.regles,
    this.audience = (total: 0, joignables: 0),
  });

  final String id;
  final String nom;
  final Groupe regles;

  /// Calculée par le serveur à chaque lecture : un segment suit les contacts.
  final Audience audience;
}
