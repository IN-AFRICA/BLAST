import '../../core/api/api.dart';
import '../../core/fichiers.dart';
import 'document.dart';
import 'documents_repository.dart';

class DocumentsApi implements DocumentsRepository {
  const DocumentsApi(this._api);

  final Api _api;

  @override
  Future<List<Document>> lister() async => [
    for (final Json d in await _api.get('documents')) _lire(d),
  ];

  @override
  Future<Document?> trouver(String id) async {
    final json = await _api.trouver('documents', id);
    return json == null ? null : _lire(json);
  }

  @override
  Future<Document> ajouter(
    FichierChoisi fichier, {
    required String nom,
    DateTime? expireLe,
  }) async => _lire(
    await _api
        .televerser('documents', fichier, {
          'nom': nom,
          'expire_le': _ecrire(expireLe),
        })
        .siRefus(const {
          'fichierRefuse': FichierNonAccepte(),
          'fichierTropGros': FichierTropGros(),
        }),
  );

  @override
  Future<Document> modifier(
    String id, {
    required String nom,
    DateTime? expireLe,
  }) async => _lire(
    await _api.put('documents/$id', {
      'nom': nom,
      'expire_le': _ecrire(expireLe),
    }) as Json,
  );

  @override
  Future<void> supprimer(String id) => _api.delete('documents/$id');

  @override
  Future<PageConsultations> consultations(String id, int page) async {
    final json = await _api.get('documents/$id/views', {'page': page}) as Json;
    return (
      total: json['total'] as int,
      consultations: [
        for (final Json c in json['resultats'])
          (
            // Null si la fiche a été supprimée depuis.
            contactId: c['contact_id'] as String? ?? '',
            nom: c['nom'] as String,
            email: c['email'] as String,
            date: lireDate(c['date'])!,
          ),
      ],
    );
  }
}

String? _ecrire(DateTime? date) => date?.toUtc().toIso8601String();

Document _lire(Json json) => Document(
  id: json['id'] as String,
  reference: json['reference'] as String,
  nom: json['nom'] as String,
  fichier: json['fichier'] as String,
  taille: json['taille'] as int,
  ajouteLe: lireDate(json['cree_le'])!,
  url: json['url'] as String,
  expireLe: lireDate(json['expire_le']),
  lecteurs: json['lecteurs'] as int,
  destinataires: json['destinataires'] as int,
);
