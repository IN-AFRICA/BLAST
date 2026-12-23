from django.db import transaction

from apps.audit.models import Action
from apps.audit.services import noter

from .contenu import nettoyer
from .models import Modele


@transaction.atomic
def enregistrer(auteur, nom: str, objet: str, html: str, modele: Modele | None = None) -> Modele:
    modele = modele or Modele()
    modele.nom, modele.objet, modele.html = nom, objet, nettoyer(html)
    modele.save()
    noter(auteur, Action.MODELE_ENREGISTRE, nom)
    return modele


@transaction.atomic
def supprimer(auteur, modele: Modele) -> None:
    noter(auteur, Action.MODELE_SUPPRIME, modele.nom)
    modele.delete()
