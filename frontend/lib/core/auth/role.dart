/// Ce qu’une personne peut faire. L’API vérifie chaque droit ; l’application
/// se contente de masquer ce qui serait refusé.
enum Droit {
  gererContacts,
  exporterContacts,

  /// Segments, modèles et campagnes, lancement compris.
  gererCampagnes,
  voirStatistiques,

  /// Utilisateurs, domaines et journal d’audit.
  administrer,
}

enum Role {
  administrateur({
    Droit.gererContacts,
    Droit.exporterContacts,
    Droit.gererCampagnes,
    Droit.voirStatistiques,
    Droit.administrer,
  }),
  gestionnaire({
    Droit.gererContacts,
    Droit.gererCampagnes,
    Droit.voirStatistiques,
  }),
  analyste({Droit.voirStatistiques});

  const Role(this._droits);
  final Set<Droit> _droits;

  bool peut(Droit droit) => _droits.contains(droit);
}
