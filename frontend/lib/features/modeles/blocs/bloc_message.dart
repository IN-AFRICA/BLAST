import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/api/api.dart';
import '../variables.dart';

enum TypeBloc {
  titre({'texte': '', 'niveau': 1, 'alignement': 'gauche'}),
  texte({'texte': '', 'alignement': 'gauche'}),
  image({
    'image': '',
    'description': '',
    'lien': '',
    'largeur': 100,
    'alignement': 'centre',
  }),
  duo({
    'image': '',
    'description': '',
    'titre': '',
    'texte': '',
    'image_a_droite': false,
  }),
  bouton({'texte': '', 'lien': 'https://', 'alignement': 'gauche'}),
  document({'texte': '', 'document': '', 'alignement': 'gauche'}),
  separateur({}),
  espace({'hauteur': 32});

  const TypeBloc(this._defauts);
  final Json _defauts;
}

enum Alignement { gauche, centre, droite }

/// Ce qui empêche d’enregistrer un bloc.
enum ErreurBloc { variable, lien, texte, document }

/// Morceau d’un message. Les champs ont les noms de l’API.
@immutable
class BlocMessage {
  BlocMessage(this.type, [Json champs = const {}])
    : _champs = {...type._defauts, ...champs};

  factory BlocMessage.lire(Json json) => BlocMessage(
    TypeBloc.values.byName(json['type'] as String),
    {...json}..remove('type'),
  );

  final TypeBloc type;
  final Json _champs;

  Json ecrire() => {'type': type.name, ..._champs};

  BlocMessage avec(String champ, Object valeur) =>
      BlocMessage(type, {..._champs, champ: valeur});

  String _texte(String champ) => _champs[champ] as String? ?? '';

  String get texte => _texte('texte');
  String get titre => _texte('titre');
  String get image => _texte('image');
  String get description => _texte('description');
  String get lien => _texte('lien');

  /// Référence du document confidentiel.
  String get document => _texte('document');
  int get niveau => _champs['niveau'] as int;

  /// En pourcentage.
  int get largeur => _champs['largeur'] as int;
  int get hauteur => _champs['hauteur'] as int;
  bool get imageADroite => _champs['image_a_droite'] as bool;
  Alignement get alignement =>
      Alignement.values.asNameMap()[_champs['alignement']] ?? Alignement.gauche;

  /// Le serveur fait les mêmes vérifications.
  ErreurBloc? get erreur {
    if (erreurVariables(texte) != null || erreurVariables(titre) != null) {
      return ErreurBloc.variable;
    }
    final avecBouton = type == TypeBloc.bouton || type == TypeBloc.document;
    if (avecBouton && texte.trim().isEmpty) return ErreurBloc.texte;
    if (type == TypeBloc.document && document.isEmpty) {
      return ErreurBloc.document;
    }
    if ((type == TypeBloc.bouton || lien.isNotEmpty) && !lienValide(lien)) {
      return ErreurBloc.lien;
    }
    return null;
  }
}

final _lien = RegExp(r'^(https?://|mailto:|tel:)[^\s/]\S*$');

bool lienValide(String lien) => _lien.hasMatch(lien);

List<BlocMessage> lireBlocs(List<dynamic> json) => [
  for (final bloc in json) BlocMessage.lire(bloc as Json),
];

/// Deux listes de blocs identiques donnent le même texte.
String ecrireBlocs(Iterable<BlocMessage> blocs) =>
    jsonEncode([for (final b in blocs) b.ecrire()]);
