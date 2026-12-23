from django.db import transaction

from apps.audit.models import Action
from apps.audit.services import noter

from .models import Segment


@transaction.atomic
def enregistrer(auteur, nom: str, regles: dict, segment: Segment | None = None) -> Segment:
    segment = segment or Segment()
    segment.nom, segment.regles = nom, regles
    segment.save()
    noter(auteur, Action.SEGMENT_ENREGISTRE, nom)
    return segment


@transaction.atomic
def supprimer(auteur, segment: Segment) -> None:
    noter(auteur, Action.SEGMENT_SUPPRIME, segment.nom)
    segment.delete()
