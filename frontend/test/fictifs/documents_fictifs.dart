import 'package:blast/core/fichiers.dart';
import 'package:blast/features/administration/journal.dart';
import 'package:blast/features/documents/document.dart';
import 'package:blast/features/documents/documents_repository.dart';

import 'journal_fictif.dart';

class DocumentsFictifs implements DocumentsRepository {
  DocumentsFictifs(this._journal);

  final JournalFictif _journal;

  static const _delai = Duration(milliseconds: 300);

  int _dernierId = 1;

  final List<Document> _documents = [
    Document(
      id: '1',
      reference: 'ref-1',
      nom: 'Rapport annuel',
      fichier: 'rapport-annuel.pdf',
      taille: 1258291,
      ajouteLe: DateTime(2026, 12, 14),
      url: 'https://blast.example/portail/d/ref-1',
      lecteurs: 2,
      destinataires: 21,
    ),
  ];

  @override
  Future<List<Document>> lister() async {
    await Future<void>.delayed(_delai);
    return List.unmodifiable(_documents);
  }

  @override
  Future<Document?> trouver(String id) async {
    await Future<void>.delayed(_delai);
    return _documents.where((d) => d.id == id).firstOrNull;
  }

  @override
  Future<Document> ajouter(
    FichierChoisi fichier, {
    required String nom,
    DateTime? expireLe,
  }) async {
    await Future<void>.delayed(_delai);
    if (!fichier.nom.endsWith('.pdf')) throw const FichierNonAccepte();
    final id = '${++_dernierId}';
    final document = Document(
      id: id,
      reference: 'ref-$id',
      nom: nom,
      fichier: fichier.nom,
      taille: fichier.octets.length,
      ajouteLe: DateTime.now(),
      url: 'https://blast.example/portail/d/ref-$id',
      expireLe: expireLe,
    );
    _documents.insert(0, document);
    _journal.noter(ActionAudit.documentAjoute, nom);
    return document;
  }

  @override
  Future<Document> modifier(
    String id, {
    required String nom,
    DateTime? expireLe,
  }) async {
    await Future<void>.delayed(_delai);
    final index = _documents.indexWhere((d) => d.id == id);
    final d = _documents[index];
    _journal.noter(ActionAudit.documentModifie, nom);
    return _documents[index] = Document(
      id: id,
      reference: d.reference,
      nom: nom,
      fichier: d.fichier,
      taille: d.taille,
      ajouteLe: d.ajouteLe,
      url: d.url,
      expireLe: expireLe,
      lecteurs: d.lecteurs,
      destinataires: d.destinataires,
    );
  }

  @override
  Future<void> supprimer(String id) async {
    await Future<void>.delayed(_delai);
    final document = _documents.firstWhere((d) => d.id == id);
    _documents.remove(document);
    _journal.noter(ActionAudit.documentSupprime, document.nom);
  }

  @override
  Future<PageConsultations> consultations(String id, int page) async {
    await Future<void>.delayed(_delai);
    final consultations = <Consultation>[
      if (id == '1')
        for (final (nom, email, jour) in [
          ('Grâce Mbuyi', 'grace.mbuyi@minesduplateau.example', 18),
          ('Aline Banza', 'aline.banza@minesduplateau.example', 17),
        ])
          (
            contactId: '1',
            nom: nom,
            email: email,
            date: DateTime(2026, 12, jour, 9, 52),
          ),
    ];
    return (consultations: consultations, total: consultations.length);
  }
}
