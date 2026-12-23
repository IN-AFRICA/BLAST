import 'package:blast/features/administration/journal.dart';
import 'package:blast/features/modeles/modele.dart';
import 'package:blast/features/modeles/modeles_repository.dart';

import 'journal_fictif.dart';

class ModelesFictifs implements ModelesRepository {
  ModelesFictifs([this._journal]);

  final JournalFictif? _journal;

  static const _delai = Duration(milliseconds: 300);

  int _dernierId = 2;

  final List<Modele> _modeles = [
    Modele(
      id: '1',
      nom: 'Invitation à une formation',
      objet: '{{prenom|Bonjour}}, une formation pour {{entreprise|vous}}',
      modifieLe: DateTime(2026, 12, 14),
      html: '''
<h1>Bonjour {{prenom|à vous}},</h1>
<p>Nous ouvrons une nouvelle session de formation à {{ville|Lubumbashi}}.</p>
<ul>
  <li>Trois jours de pratique</li>
  <li>Un groupe de douze personnes</li>
</ul>
<p><a href="https://www.example.com/formation" style="display: inline-block; padding: 12px 24px; background-color: #004AAD; color: #FFFFFF; text-decoration: none">Voir le programme</a></p>
<p>À bientôt,<br>L’équipe IN AFRICA</p>''',
    ),
    Modele(
      id: '2',
      nom: 'Nouvelles du mois',
      objet: 'Les nouvelles d’IN AFRICA',
      modifieLe: DateTime(2026, 11, 30),
      html: '''
<h1>Les nouvelles du mois</h1>
<p>Bonjour {{prenom|à vous}},</p>
<p>Voici ce qui a marqué le mois chez <strong>IN AFRICA</strong>.</p>
<h2>À la une</h2>
<p>Votre texte ici. <a href="https://www.example.com/actualites">Lire la suite</a></p>''',
    ),
  ];

  /// Pour les campagnes fictives.
  Modele? parId(String id) => _modeles.where((m) => m.id == id).firstOrNull;

  @override
  Future<List<Modele>> lister() async {
    await Future<void>.delayed(_delai);
    return List.unmodifiable(_modeles);
  }

  @override
  Future<Modele?> trouver(String id) async {
    await Future<void>.delayed(_delai);
    return parId(id);
  }

  @override
  Future<Modele> enregistrer(Modele modele) async {
    await Future<void>.delayed(_delai);
    final index = _modeles.indexWhere((m) => m.id == modele.id);
    if (index < 0 && modele.id.isNotEmpty) throw Exception('Modèle supprimé');
    final enregistre = Modele(
      id: index < 0 ? '${++_dernierId}' : modele.id,
      nom: modele.nom,
      objet: modele.objet,
      html: modele.html,
      modifieLe: DateTime.now(),
    );
    if (index >= 0) _modeles.removeAt(index);
    _journal?.noter(ActionAudit.modeleEnregistre, enregistre.nom);
    // Le dernier modifié en tête de liste.
    _modeles.insert(0, enregistre);
    return enregistre;
  }

  @override
  Future<void> supprimer(String id) async {
    await Future<void>.delayed(_delai);
    for (final m in _modeles.where((m) => m.id == id)) {
      _journal?.noter(ActionAudit.modeleSupprime, m.nom);
    }
    _modeles.removeWhere((m) => m.id == id);
  }
}
