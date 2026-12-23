from enum import StrEnum

from django.db import models


class Role(models.TextChoices):
    ADMINISTRATEUR = "administrateur"
    GESTIONNAIRE = "gestionnaire"
    ANALYSTE = "analyste"


class Droit(StrEnum):
    ETRE_CONNECTE = "etreConnecte"
    GERER_CONTACTS = "gererContacts"
    EXPORTER_CONTACTS = "exporterContacts"
    GERER_CAMPAGNES = "gererCampagnes"
    VOIR_STATISTIQUES = "voirStatistiques"
    ADMINISTRER = "administrer"


DROITS = {
    Role.ADMINISTRATEUR: frozenset(Droit),
    Role.GESTIONNAIRE: frozenset(
        {Droit.ETRE_CONNECTE, Droit.GERER_CONTACTS, Droit.GERER_CAMPAGNES, Droit.VOIR_STATISTIQUES}
    ),
    Role.ANALYSTE: frozenset({Droit.ETRE_CONNECTE, Droit.VOIR_STATISTIQUES}),
}
