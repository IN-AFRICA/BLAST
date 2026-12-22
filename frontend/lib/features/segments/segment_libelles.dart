import '../../l10n/app_localizations.dart';
import 'segment.dart';

extension ChampSegmentLibelle on ChampSegment {
  String libelle(AppLocalizations l10n) => switch (this) {
    ChampSegment.secteur => l10n.secteur,
    ChampSegment.ville => l10n.ville,
    ChampSegment.province => l10n.province,
    ChampSegment.pays => l10n.pays,
    ChampSegment.categorie => l10n.categorie,
    ChampSegment.taille => l10n.tailleEntreprise,
    ChampSegment.tag => l10n.centreInteret,
    ChampSegment.entreprise => l10n.entreprise,
    ChampSegment.poste => l10n.poste,
  };
}

extension LiaisonLibelle on Liaison {
  String libelle(AppLocalizations l10n) => switch (this) {
    Liaison.toutes => l10n.liaisonToutes,
    Liaison.auMoinsUne => l10n.liaisonAuMoinsUne,
    Liaison.aucune => l10n.liaisonAucune,
  };
}

/// Les règles en une phrase : « Secteur : Mines et Ville : Goma, sauf … ».
String resumer(Regle regle, AppLocalizations l10n) => switch (regle) {
  Condition(:final champ, :final valeurs) =>
    champ.texteLibre
        ? l10n.resumeContient(champ.libelle(l10n), valeurs.join(', '))
        : l10n.resumeParmi(
            champ.libelle(l10n),
            valeurs.join(' ${l10n.liaisonOu} '),
          ),
  Groupe(:final liaison, :final regles) => switch (liaison) {
    Liaison.toutes => _resumerToutes(regles, l10n),
    Liaison.auMoinsUne => _joindre(regles, l10n.liaisonOu, l10n),
    Liaison.aucune => l10n.resumeTousSauf(_exclus(regles, l10n)),
  },
};

/// Les exclusions viennent à la fin : « A et B, sauf C ».
String _resumerToutes(List<Regle> regles, AppLocalizations l10n) {
  bool exclusion(Regle r) => r is Groupe && r.liaison == Liaison.aucune;
  final gardees = regles.where((r) => !exclusion(r)).toList();
  if (gardees.isEmpty) return _joindre(regles, l10n.liaisonEt, l10n);
  return [
    _joindre(gardees, l10n.liaisonEt, l10n),
    for (final r in regles.where(exclusion))
      l10n.resumeSauf(_exclus((r as Groupe).regles, l10n)),
  ].join(', ');
}

String _exclus(List<Regle> regles, AppLocalizations l10n) {
  final texte = _joindre(regles, l10n.liaisonOu, l10n);
  return regles.length > 1 ? '($texte)' : texte;
}

String _joindre(List<Regle> regles, String mot, AppLocalizations l10n) => regles
    .map((r) {
      final texte = resumer(r, l10n);
      // Les parenthèses lèvent l’ambiguïté entre « et » et « ou ».
      final groupe = r is Groupe && r.regles.length > 1;
      return groupe && regles.length > 1 ? '($texte)' : texte;
    })
    .join(' $mot ');
