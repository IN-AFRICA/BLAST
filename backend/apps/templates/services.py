from django.db import transaction

from apps.audit.models import Action
from apps.audit.services import noter

from .blocs import rendre
from .contenu import nettoyer
from .models import Modele


@transaction.atomic
def enregistrer(
    auteur, nom: str, objet: str, html: str = "", blocs: list | None = None, modele: Modele | None = None
) -> Modele:
    modele = modele or Modele()
    modele.nom, modele.objet, modele.blocs = nom, objet, blocs
    modele.html = nettoyer(html) if blocs is None else rendre(blocs)
    modele.save()
    noter(auteur, Action.MODELE_ENREGISTRE, nom)
    return modele


@transaction.atomic
def supprimer(auteur, modele: Modele) -> None:
    noter(auteur, Action.MODELE_SUPPRIME, modele.nom)
    modele.delete()
