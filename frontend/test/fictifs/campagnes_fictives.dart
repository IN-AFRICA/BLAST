import 'dart:math';

import 'package:blast/features/administration/journal.dart';
import 'package:blast/features/campagnes/campagne.dart';
import 'package:blast/features/campagnes/campagnes_repository.dart';
import 'package:blast/features/contacts/contact.dart';
import 'package:blast/features/modeles/modele.dart';
import 'package:blast/features/segments/segment.dart';

import 'contacts_fictifs.dart';
import 'journal_fictif.dart';
import 'modeles_fictifs.dart';
import 'segments_fictifs.dart';

/// Ce que le serveur gardera d’une campagne.
class _Fiche {
  _Fiche(this.campagne);

  Campagne campagne;

  /// Figés au lancement ou à la programmation.
  Modele? message;
  Groupe? regles;

  List<Envoi> envois = [];
}

/// Campagnes simulées : aucun message ne part. Un lot avance à chaque lecture
/// d’une campagne en cours, avec des résultats tirés des numéros de contact.
class CampagnesFictives implements CampagnesRepository {
  CampagnesFictives(
    this._contacts,
    this._segments,
    this._modeles, [
    this._journal,
  ]) {
    _exemples();
    _contacts.envoisDe = (id) => [
      for (final (campagne, envois) in resultats)
        for (final e in envois)
          if (e.contactId == id) (campagne, e),
    ];
  }

  final ContactsFictifs _contacts;
  final SegmentsFictifs _segments;
  final ModelesFictifs _modeles;
  final JournalFictif? _journal;

  static const _delai = Duration(milliseconds: 300);

  /// Pour voir la progression malgré le petit nombre de contacts fictifs.
  static const _lotMax = 10;

  int _dernierId = 0;

  /// La plus récente en tête.
  final List<_Fiche> _fiches = [];

  /// Pour les statistiques fictives.
  List<Campagne> get lancees => [
    for (final f in _fiches)
      if (f.campagne.etat.lancee) _voir(f),
  ];

  List<(Campagne, List<Envoi>)> get resultats => [
    for (final f in _fiches)
      if (f.campagne.etat.lancee) (f.campagne, f.envois),
  ];

  static Bilan bilan(Iterable<Envoi> envois) {
    int compter(bool Function(Envoi) test) => envois.where(test).length;
    return Bilan(
      destinataires: envois.length,
      envoyes: compter(
        (e) => e.etat == EtatEnvoi.envoye || e.etat == EtatEnvoi.rebond,
      ),
      ignores: compter((e) => e.etat == EtatEnvoi.ignore),
      rebonds: compter((e) => e.etat == EtatEnvoi.rebond),
      ouverts: compter((e) => e.ouvert),
      cliques: compter((e) => e.clique),
      desabonnes: compter((e) => e.desabonne),
      plaintes: compter((e) => e.plainte),
    );
  }

  void _exemples() {
    final maintenant = DateTime.now();
    DateTime jour(int decalage) => DateTime(
      maintenant.year,
      maintenant.month,
      maintenant.day + decalage,
      9,
    );
    for (final (nom, modele, segment, ilYA, derniere) in [
      ('Rentrée des formations', '1', '2', 99, false),
      ('Lettre d’information n° 2', '2', null, 78, false),
      ('Lettre d’information n° 3', '2', null, 20, true),
    ]) {
      final lancee = jour(-ilYA);
      final fiche = _Fiche(
        Campagne(
          id: '${++_dernierId}',
          nom: nom,
          modeleId: modele,
          segmentId: segment,
          etat: EtatCampagne.terminee,
          testeeLe: lancee.subtract(const Duration(days: 1)),
          lanceeLe: lancee,
          termineeLe: lancee.add(const Duration(minutes: 1)),
        ),
      )..message = _modeles.parId(modele);
      final regles = _regles(segment)!;
      fiche.envois = [
        for (final c in _contacts.tous)
          if (c.consentement != null && correspond(regles, c))
            // Les refus connus aujourd’hui datent de la dernière campagne.
            _resultat(
              fiche,
              c,
              statut: derniere ? c.statut : StatutContact.actif,
            ),
      ];
      _fiches.insert(0, fiche);
    }
    _fiches
      ..insert(
        0,
        _Fiche(
            Campagne(
              id: '${++_dernierId}',
              nom: 'Lettre d’information n° 4',
              modeleId: '2',
              etat: EtatCampagne.programmee,
              testeeLe: maintenant,
              programmeePour: jour(7),
            ),
          )
          ..message = _modeles.parId('2')
          ..regles = _regles(null),
      )
      ..insert(
        0,
        _Fiche(
          Campagne(
            id: '${++_dernierId}',
            nom: 'Formation pour les mines',
            modeleId: '1',
            segmentId: '1',
          ),
        ),
      );
  }

  /// Un groupe vide accepte tout le monde. Null si le segment n’existe plus.
  Groupe? _regles(String? segmentId) => segmentId == null
      ? Groupe(regles: const [])
      : _segments.parId(segmentId)?.regles;

  _Fiche _fiche(String id, Set<EtatCampagne> attendus) {
    final fiche = _fiches.where((f) => f.campagne.id == id).firstOrNull;
    if (fiche == null || !attendus.contains(fiche.campagne.etat)) {
      throw Exception('Action impossible dans cet état');
    }
    return fiche;
  }

  void _changer(
    _Fiche fiche,
    EtatCampagne etat, {
    DateTime? testeeLe,
    DateTime? programmeePour,
    DateTime? lanceeLe,
    DateTime? termineeLe,
  }) {
    final c = fiche.campagne;
    fiche.campagne = Campagne(
      id: c.id,
      nom: c.nom,
      modeleId: c.modeleId,
      segmentId: c.segmentId,
      parLot: c.parLot,
      pauseMinutes: c.pauseMinutes,
      etat: etat,
      testeeLe: testeeLe ?? c.testeeLe,
      programmeePour: programmeePour,
      lanceeLe: lanceeLe ?? c.lanceeLe,
      termineeLe: termineeLe,
    );
  }

  /// La campagne complétée de ce qui se calcule.
  Campagne _voir(_Fiche fiche) {
    final c = fiche.campagne;
    final regles = fiche.regles ?? _regles(c.segmentId);
    return Campagne(
      id: c.id,
      nom: c.nom,
      modeleId: c.modeleId,
      segmentId: c.segmentId,
      segmentNom: c.segmentId == null
          ? null
          : _segments.parId(c.segmentId!)?.nom,
      parLot: c.parLot,
      pauseMinutes: c.pauseMinutes,
      parHeure: 40,
      etat: c.etat,
      message: fiche.message ?? _modeles.parId(c.modeleId),
      audience: c.etat.lancee || regles == null
          ? null
          : _segments.audience(regles),
      testeeLe: c.testeeLe,
      programmeePour: c.programmeePour,
      lanceeLe: c.lanceeLe,
      termineeLe: c.termineeLe,
      bilan: bilan(fiche.envois),
    );
  }

  Envoi _resultat(_Fiche fiche, Contact contact, {StatutContact? statut}) {
    final tirage =
        int.parse(contact.id) * 7 + int.parse(fiche.campagne.id) * 11;
    final issue =
        statut ??
        switch (tirage % 40) {
          5 => StatutContact.rebond,
          11 => StatutContact.desabonne,
          _ => StatutContact.actif,
        };
    final remis = issue != StatutContact.rebond;
    return Envoi(
      contactId: contact.id,
      nom: contact.nomAffiche,
      email: contact.email,
      etat: remis ? EtatEnvoi.envoye : EtatEnvoi.rebond,
      ouvert: remis && tirage % 10 < 4,
      clique: remis && (tirage % 10 == 0 || tirage % 20 == 3),
      desabonne: issue == StatutContact.desabonne,
      plainte: issue == StatutContact.plainte,
    );
  }

  void _demarrer(_Fiche fiche) {
    final regles = fiche.regles!;
    fiche.envois = [
      for (final c in _contacts.tous)
        if (c.joignable && correspond(regles, c))
          Envoi(contactId: c.id, nom: c.nomAffiche, email: c.email),
    ];
    _changer(fiche, EtatCampagne.enCours, lanceeLe: DateTime.now());
  }

  /// Envoie le lot suivant. Chaque contact est vérifié une dernière fois : un
  /// désabonnement compte jusqu’au bout.
  void _avancer(_Fiche fiche) {
    final depart = fiche.campagne.programmeePour;
    if (fiche.campagne.etat == EtatCampagne.programmee &&
        !depart!.isAfter(DateTime.now())) {
      _demarrer(fiche);
    }
    if (fiche.campagne.etat != EtatCampagne.enCours) return;
    var reste = min(fiche.campagne.parLot, _lotMax);
    for (final (i, envoi) in fiche.envois.indexed) {
      if (envoi.etat != EtatEnvoi.enAttente) continue;
      if (reste-- == 0) return;
      final contact = _contacts.tous
          .where((c) => c.id == envoi.contactId)
          .firstOrNull;
      if (contact == null || !contact.joignable) {
        fiche.envois[i] = _avecEtat(envoi, EtatEnvoi.ignore);
        continue;
      }
      final resultat = fiche.envois[i] = _resultat(fiche, contact);
      if (resultat.etat == EtatEnvoi.rebond) {
        _contacts.signaler(contact.id, StatutContact.rebond);
      } else if (resultat.desabonne) {
        _contacts.signaler(contact.id, StatutContact.desabonne);
      }
    }
    if (fiche.envois.every((e) => e.etat != EtatEnvoi.enAttente)) {
      _changer(fiche, EtatCampagne.terminee, termineeLe: DateTime.now());
    }
  }

  Envoi _avecEtat(Envoi envoi, EtatEnvoi etat) => Envoi(
    contactId: envoi.contactId,
    nom: envoi.nom,
    email: envoi.email,
    etat: etat,
  );

  @override
  Future<List<Campagne>> lister() async {
    await Future<void>.delayed(_delai);
    return _fiches.map(_voir).toList();
  }

  @override
  Future<Campagne?> trouver(String id) async {
    await Future<void>.delayed(_delai);
    final fiche = _fiches.where((f) => f.campagne.id == id).firstOrNull;
    if (fiche == null) return null;
    _avancer(fiche);
    return _voir(fiche);
  }

  @override
  Future<Campagne> enregistrer(Campagne campagne) async {
    await Future<void>.delayed(_delai);
    final ancienne = campagne.id.isEmpty
        ? null
        : _fiche(campagne.id, {EtatCampagne.brouillon});
    final enregistree = Campagne(
      id: ancienne?.campagne.id ?? '${++_dernierId}',
      nom: campagne.nom,
      modeleId: campagne.modeleId,
      segmentId: campagne.segmentId,
      parLot: campagne.parLot,
      pauseMinutes: campagne.pauseMinutes,
      // Un autre message doit être testé à son tour.
      testeeLe: ancienne?.campagne.modeleId == campagne.modeleId
          ? ancienne?.campagne.testeeLe
          : null,
    );
    final fiche = ancienne ?? _Fiche(enregistree);
    fiche.campagne = enregistree;
    if (ancienne == null) _fiches.insert(0, fiche);
    _journal?.noter(ActionAudit.campagneEnregistree, campagne.nom);
    return _voir(fiche);
  }

  @override
  Future<void> supprimer(String id) async {
    await Future<void>.delayed(_delai);
    final fiche = _fiche(id, {EtatCampagne.brouillon});
    _fiches.remove(fiche);
    _journal?.noter(ActionAudit.campagneSupprimee, fiche.campagne.nom);
  }

  @override
  Future<void> envoyerTest(String id, List<String> adresses) async {
    await Future<void>.delayed(_delai);
    final fiche = _fiche(id, {EtatCampagne.brouillon});
    if (_voir(fiche).message == null) throw Exception('Modèle supprimé');
    _changer(fiche, EtatCampagne.brouillon, testeeLe: DateTime.now());
    _journal?.noter(ActionAudit.campagneTestee, fiche.campagne.nom);
  }

  @override
  Future<void> lancer(String id, {DateTime? quand}) async {
    await Future<void>.delayed(_delai);
    final fiche = _fiche(id, {EtatCampagne.brouillon});
    if (!_voir(fiche).prete) throw Exception('Campagne incomplète');
    fiche
      ..message = _modeles.parId(fiche.campagne.modeleId)
      ..regles = _regles(fiche.campagne.segmentId);
    if (quand == null) {
      _demarrer(fiche);
    } else {
      _changer(fiche, EtatCampagne.programmee, programmeePour: quand);
    }
    _journal?.noter(
      quand == null
          ? ActionAudit.campagneLancee
          : ActionAudit.campagneProgrammee,
      fiche.campagne.nom,
    );
  }

  @override
  Future<void> suspendre(String id) async {
    await Future<void>.delayed(_delai);
    final fiche = _fiche(id, {EtatCampagne.enCours});
    _changer(fiche, EtatCampagne.enPause);
    _journal?.noter(ActionAudit.campagneSuspendue, fiche.campagne.nom);
  }

  @override
  Future<void> reprendre(String id) async {
    await Future<void>.delayed(_delai);
    final fiche = _fiche(id, {EtatCampagne.enPause});
    _changer(fiche, EtatCampagne.enCours);
    _journal?.noter(ActionAudit.campagneReprise, fiche.campagne.nom);
  }

  @override
  Future<void> annuler(String id) async {
    await Future<void>.delayed(_delai);
    final fiche = _fiche(id, {
      EtatCampagne.programmee,
      EtatCampagne.enCours,
      EtatCampagne.enPause,
    });
    if (fiche.campagne.etat == EtatCampagne.programmee) {
      fiche
        ..message = null
        ..regles = null;
      _changer(fiche, EtatCampagne.brouillon);
    } else {
      fiche.envois = [
        for (final e in fiche.envois)
          e.etat == EtatEnvoi.enAttente ? _avecEtat(e, EtatEnvoi.annule) : e,
      ];
      _changer(fiche, EtatCampagne.annulee, termineeLe: DateTime.now());
    }
    _journal?.noter(ActionAudit.campagneAnnulee, fiche.campagne.nom);
  }

  @override
  Future<PageEnvois> destinataires(
    String id, {
    EtatEnvoi? etat,
    int page = 0,
  }) async {
    await Future<void>.delayed(_delai);
    final trouves = [
      for (final e
          in _fiches.where((f) => f.campagne.id == id).firstOrNull?.envois ??
              const <Envoi>[])
        if (etat == null || e.etat == etat) e,
    ];
    return (
      envois: trouves
          .skip(page * CampagnesRepository.parPage)
          .take(CampagnesRepository.parPage)
          .toList(),
      total: trouves.length,
    );
  }
}
