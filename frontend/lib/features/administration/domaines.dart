import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'journal.dart';

/// Enregistrement DNS à créer chez l’hébergeur du domaine.
typedef EnregistrementDns = ({
  /// SPF, DKIM ou DMARC.
  String role,
  String nom,
  String valeur,
  bool verifie,
});

@immutable
class Domaine {
  const Domaine({required this.id, required this.nom, required this.dns});

  final String id;
  final String nom;

  /// Tous de type TXT.
  final List<EnregistrementDns> dns;

  /// Blast n’envoie que depuis un domaine vérifié.
  bool get verifie => dns.every((e) => e.verifie);
}

class DomaineExistant implements Exception {
  const DomaineExistant();
}

abstract interface class DomainesRepository {
  Future<List<Domaine>> lister();

  /// Lève [DomaineExistant].
  Future<void> ajouter(String nom);

  /// Relit les enregistrements DNS.
  Future<void> verifier(String id);

  Future<void> supprimer(String id);
}

/// PROVISOIRE : ne lit aucun DNS. Les adresses et la clé sont des exemples ; le
/// serveur donnera les vraies. Vérifier un domaine le déclare toujours prêt.
class DomainesFictifs implements DomainesRepository {
  DomainesFictifs(this._journal);

  final JournalFictif _journal;

  static const _delai = Duration(milliseconds: 300);

  int _dernierId = 1;

  final List<Domaine> _domaines = [
    _domaine('1', 'news.blast.example', verifie: true),
  ];

  static Domaine _domaine(String id, String nom, {required bool verifie}) =>
      Domaine(
        id: id,
        nom: nom,
        dns: [
          (
            role: 'SPF',
            nom: nom,
            valeur: 'v=spf1 ip4:192.0.2.10 -all',
            verifie: verifie,
          ),
          (
            role: 'DKIM',
            nom: 'blast._domainkey.$nom',
            valeur: 'v=DKIM1; k=rsa; p=CLE_PUBLIQUE_EXEMPLE',
            verifie: verifie,
          ),
          (
            role: 'DMARC',
            nom: '_dmarc.$nom',
            valeur: 'v=DMARC1; p=none; rua=mailto:dmarc@$nom',
            verifie: verifie,
          ),
        ],
      );

  @override
  Future<List<Domaine>> lister() async {
    await Future<void>.delayed(_delai);
    return List.unmodifiable(_domaines);
  }

  @override
  Future<void> ajouter(String nom) async {
    await Future<void>.delayed(_delai);
    if (_domaines.any((d) => d.nom == nom)) throw const DomaineExistant();
    _domaines.add(_domaine('${++_dernierId}', nom, verifie: false));
    _journal.noter(ActionAudit.domaineAjoute, nom);
  }

  @override
  Future<void> verifier(String id) async {
    await Future<void>.delayed(_delai);
    final index = _domaines.indexWhere((d) => d.id == id);
    _domaines[index] = _domaine(id, _domaines[index].nom, verifie: true);
  }

  @override
  Future<void> supprimer(String id) async {
    await Future<void>.delayed(_delai);
    final domaine = _domaines.firstWhere((d) => d.id == id);
    _domaines.remove(domaine);
    _journal.noter(ActionAudit.domaineSupprime, domaine.nom);
  }
}

final domainesRepositoryProvider = Provider<DomainesRepository>(
  (ref) => DomainesFictifs(ref.watch(journalFictifProvider)),
);

final domainesProvider = FutureProvider.autoDispose<List<Domaine>>(
  (ref) => ref.watch(domainesRepositoryProvider).lister(),
);
