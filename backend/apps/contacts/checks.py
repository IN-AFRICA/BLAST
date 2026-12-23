from django.core.checks import Error, Tags, register
from django.db import connections


@register(Tags.database)
def verifier_collation(app_configs, databases=None, **kwargs):
    """Les autres collations de MySQL confondent « Événements » et « evenements »."""
    erreurs = []
    for alias in databases or []:
        connexion = connections[alias]
        if connexion.vendor != "mysql":
            continue
        with connexion.cursor() as curseur:
            curseur.execute("SELECT DATABASE(), @@collation_database")
            nom, collation = curseur.fetchone()
        if collation != "utf8mb4_bin":
            erreurs.append(
                Error(
                    f"La base « {nom} » utilise la collation {collation}.",
                    hint=f"Avant « migrate » : ALTER DATABASE `{nom}` CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;",
                    id="contacts.E001",
                )
            )
    return erreurs
