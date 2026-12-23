from django.db import transaction
from django.utils import timezone

from apps.campaigns.models import Destinataire, Evenement, Lien, TypeEvenement
from apps.contacts.models import Statut
from apps.contacts.services import bloquer_adresse
from apps.portal.liens import personnaliser


def _marquer(destinataire_pk: int, *champs: str) -> None:
    for champ in champs:
        Destinataire.objects.filter(pk=destinataire_pk, **{champ: None}).update(**{champ: timezone.now()})


@transaction.atomic
def noter_ouverture(destinataire_pk: int) -> None:
    if Destinataire.objects.filter(pk=destinataire_pk, ouvert_le=None).exists():
        Evenement.objects.create(destinataire_id=destinataire_pk, type=TypeEvenement.OUVERT)
        _marquer(destinataire_pk, "ouvert_le")


@transaction.atomic
def noter_clic(destinataire_pk: int, lien_pk: int) -> str | None:
    lien = Lien.objects.filter(pk=lien_pk, campagne__destinataires=destinataire_pk).first()
    if lien is None:
        return None
    Evenement.objects.create(destinataire_id=destinataire_pk, type=TypeEvenement.CLIQUE, lien=lien)
    _marquer(destinataire_pk, "ouvert_le", "clique_le")
    return personnaliser(lien.url, destinataire_pk)


@transaction.atomic
def desabonner(destinataire: Destinataire) -> None:
    if destinataire.desabonne_le is None:
        Evenement.objects.create(destinataire=destinataire, type=TypeEvenement.DESABONNE)
        _marquer(destinataire.pk, "desabonne_le")
    bloquer_adresse(destinataire.email, Statut.DESABONNE)
    if destinataire.contact and destinataire.contact.email != destinataire.email:
        bloquer_adresse(destinataire.contact.email, Statut.DESABONNE)
