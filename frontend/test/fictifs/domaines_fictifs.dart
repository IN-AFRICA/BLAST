import 'package:blast/features/administration/domaines.dart';
import 'package:blast/features/administration/journal.dart';

import 'journal_fictif.dart';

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
