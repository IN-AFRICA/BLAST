import 'package:flutter/foundation.dart';

import 'bloc_message.dart';

/// Un bloc et son numéro, qui ne change pas quand on le déplace.
typedef BlocPlace = ({int cle, BlocMessage bloc});

/// Blocs du message en cours d’écriture, dans l’ordre, et celui qui est choisi.
class BlocsController extends ChangeNotifier {
  BlocsController(Iterable<BlocMessage> blocs) {
    _places.addAll(blocs.map(_placer));
  }

  final List<BlocPlace> _places = [];
  int _derniere = 0;
  int? _choisi;

  List<BlocPlace> get places => List.unmodifiable(_places);
  List<BlocMessage> get blocs => [for (final p in _places) p.bloc];
  int? get choisi => _choisi;
  bool get correct => _places.every((p) => p.bloc.erreur == null);

  BlocPlace _placer(BlocMessage bloc) => (cle: ++_derniere, bloc: bloc);

  int rang(int cle) => _places.indexWhere((p) => p.cle == cle);

  BlocMessage? bloc(int? cle) =>
      _places.where((p) => p.cle == cle).firstOrNull?.bloc;

  void choisir(int? cle) {
    _choisi = cle;
    notifyListeners();
  }

  /// Après le bloc choisi, ou à la fin.
  void ajouter(BlocMessage bloc) {
    final place = _placer(bloc);
    final rangChoisi = _choisi == null ? -1 : rang(_choisi!);
    _places.insert(rangChoisi < 0 ? _places.length : rangChoisi + 1, place);
    choisir(place.cle);
  }

  void remplacer(int cle, BlocMessage bloc) {
    final i = rang(cle);
    if (i < 0) return;
    _places[i] = (cle: cle, bloc: bloc);
    notifyListeners();
  }

  /// [vers] est le rang voulu à l’arrivée.
  void deplacer(int de, int vers) {
    if (vers < 0 || vers >= _places.length) return;
    _places.insert(vers, _places.removeAt(de));
    notifyListeners();
  }

  void retirer(int cle) {
    _places.removeAt(rang(cle));
    choisir(null);
  }

  void remettre(int rang, BlocPlace place) {
    _places.insert(rang.clamp(0, _places.length), place);
    notifyListeners();
  }
}
