import 'package:blast/features/administration/journal.dart';

class JournalFictif implements JournalRepository {
  JournalFictif(this._auteur);

  final String Function() _auteur;

  static DateTime _ilYA(int jours) {
    final jour = DateTime.now();
    return DateTime(jour.year, jour.month, jour.day - jours, 9);
  }

  final List<EntreeAudit> _entrees = [
    (
      date: _ilYA(20),
      auteur: 'gestion@blast.example',
      action: ActionAudit.campagneLancee,
      objet: 'Lettre d’information n° 3',
    ),
    (
      date: _ilYA(23),
      auteur: 'gestion@blast.example',
      action: ActionAudit.modeleEnregistre,
      objet: 'Nouvelles du mois',
    ),
    (
      date: _ilYA(26),
      auteur: 'admin@blast.example',
      action: ActionAudit.utilisateurInvite,
      objet: 'analyse@blast.example',
    ),
  ];

  void noter(ActionAudit action, String objet, {String? auteur}) =>
      _entrees.insert(0, (
        date: DateTime.now(),
        auteur: auteur ?? _auteur(),
        action: action,
        objet: objet,
      ));

  @override
  Future<PageAudit> lire({ActionAudit? action, int page = 0}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final trouvees = _entrees
        .where((e) => action == null || e.action == action)
        .toList();
    return (
      entrees: trouvees
          .skip(page * JournalRepository.parPage)
          .take(JournalRepository.parPage)
          .toList(),
      total: trouvees.length,
    );
  }
}
