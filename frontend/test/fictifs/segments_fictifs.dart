import 'package:blast/core/texte.dart';
import 'package:blast/features/administration/journal.dart';
import 'package:blast/features/contacts/contact.dart';
import 'package:blast/features/segments/segment.dart';
import 'package:blast/features/segments/segments_repository.dart';

import 'contacts_fictifs.dart';
import 'journal_fictif.dart';

/// Segments calculés sur les contacts fictifs.
class SegmentsFictifs implements SegmentsRepository {
  SegmentsFictifs(this._contacts, [this._journal]);

  final ContactsFictifs _contacts;
  final JournalFictif? _journal;

  static const _delai = Duration(milliseconds: 300);

  int _dernierId = 2;

  final List<Segment> _segments = [
    Segment(
      id: '1',
      nom: 'Entreprises minières du Katanga',
      regles: Groupe(
        regles: [
          Condition(valeurs: const ['Mines']),
          Condition(
            champ: ChampSegment.ville,
            valeurs: const ['Lubumbashi', 'Kolwezi', 'Likasi'],
          ),
        ],
      ),
    ),
    Segment(
      id: '2',
      nom: 'Formation et emploi, sans les ONG',
      regles: Groupe(
        regles: [
          Condition(
            champ: ChampSegment.tag,
            valeurs: const ['Formation', 'Emploi'],
          ),
          Groupe(
            liaison: Liaison.aucune,
            regles: [
              Condition(valeurs: const ['ONG']),
            ],
          ),
        ],
      ),
    ),
  ];

  /// Pour les campagnes fictives.
  Segment? parId(String id) => _segments.where((s) => s.id == id).firstOrNull;

  Audience audience(Groupe regles) {
    final trouves = _contacts.tous.where((c) => correspond(regles, c)).toList();
    return (
      total: trouves.length,
      joignables: trouves.where((c) => c.joignable).length,
    );
  }

  Segment _avecAudience(Segment s) => Segment(
    id: s.id,
    nom: s.nom,
    regles: s.regles,
    audience: audience(s.regles),
  );

  @override
  Future<List<Segment>> lister() async {
    await Future<void>.delayed(_delai);
    return _segments.map(_avecAudience).toList();
  }

  @override
  Future<Segment?> trouver(String id) async {
    await Future<void>.delayed(_delai);
    return _segments.where((s) => s.id == id).map(_avecAudience).firstOrNull;
  }

  @override
  Future<Segment> enregistrer(Segment segment) async {
    await Future<void>.delayed(_delai);
    _journal?.noter(ActionAudit.segmentEnregistre, segment.nom);
    if (segment.id.isEmpty) {
      final nouveau = Segment(
        id: '${++_dernierId}',
        nom: segment.nom,
        regles: segment.regles,
      );
      _segments.insert(0, nouveau);
      return _avecAudience(nouveau);
    }
    final index = _segments.indexWhere((s) => s.id == segment.id);
    if (index < 0) throw Exception('Segment supprimé');
    _segments[index] = segment;
    return _avecAudience(segment);
  }

  @override
  Future<void> supprimer(String id) async {
    await Future<void>.delayed(_delai);
    for (final s in _segments.where((s) => s.id == id)) {
      _journal?.noter(ActionAudit.segmentSupprime, s.nom);
    }
    _segments.removeWhere((s) => s.id == id);
  }

  @override
  Future<Audience> compter(Groupe regles) async {
    await Future<void>.delayed(_delai);
    return audience(regles);
  }
}

/// Applique une règle à un contact. Le serveur fera ce travail en SQL.
bool correspond(Regle regle, Contact contact) => switch (regle) {
  Groupe(:final liaison, :final regles) => switch (liaison) {
    Liaison.toutes => regles.every((r) => correspond(r, contact)),
    Liaison.auMoinsUne => regles.any((r) => correspond(r, contact)),
    Liaison.aucune => !regles.any((r) => correspond(r, contact)),
  },
  Condition(:final champ, :final valeurs) => switch (champ) {
    ChampSegment.secteur => valeurs.contains(contact.secteur),
    ChampSegment.ville => valeurs.contains(contact.ville),
    ChampSegment.province => valeurs.contains(contact.province),
    ChampSegment.pays => valeurs.contains(contact.pays),
    ChampSegment.categorie => valeurs.contains(contact.categorie),
    ChampSegment.taille => valeurs.contains(contact.taille),
    ChampSegment.tag => valeurs.any(contact.tags.contains),
    ChampSegment.entreprise => _contient(contact.entreprise, valeurs),
    ChampSegment.poste => _contient(contact.poste, valeurs),
  },
};

bool _contient(String texte, List<String> valeurs) =>
    valeurs.any((v) => simplifier(texte).contains(simplifier(v)));
