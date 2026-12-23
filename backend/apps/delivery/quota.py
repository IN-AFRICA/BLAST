from datetime import datetime, timedelta

from django.conf import settings
from django.utils import timezone

from apps.campaigns.models import Campagne, Destinataire, Etat, EtatEnvoi
from apps.contacts.models import Contact

_HEURE = timedelta(hours=1)

# Messages encore permis dans l’heure, et quand la prochaine place se libère.
Places = tuple[int | None, datetime | None]


def _campagnes():
    partis = Destinataire.objects.filter(traite_le__gt=timezone.now() - _HEURE)
    return partis.exclude(etat__in=[EtatEnvoi.EN_ATTENTE, EtatEnvoi.IGNORE]).order_by("traite_le")


def _confirmations():
    parties = Contact.objects.filter(confirmation_demandee_le__gt=timezone.now() - _HEURE)
    return parties.order_by("confirmation_demandee_le")


def _reste(limite: int, *envois) -> Places:
    premiers = [envoi.first() for envoi in envois]
    nombre = sum(envoi.count() for envoi in envois)
    return max(0, limite - nombre), min(filter(None, premiers), default=timezone.now()) + _HEURE


def places() -> Places:
    if not settings.ENVOIS_PAR_HEURE:
        return None, None
    return _reste(
        settings.ENVOIS_PAR_HEURE,
        _campagnes().values_list("traite_le", flat=True),
        _confirmations().values_list("confirmation_demandee_le", flat=True),
    )


def places_confirmations() -> Places:
    """Au plus la moitié pendant une campagne, pour qu’aucune des deux files n’attende l’autre."""
    toutes = places()
    if not settings.ENVOIS_PAR_HEURE or not Campagne.objects.filter(etat=Etat.EN_COURS).exists():
        return toutes
    moitie = _reste(
        max(1, settings.ENVOIS_PAR_HEURE // 2),
        _confirmations().values_list("confirmation_demandee_le", flat=True),
    )
    return min(toutes, moitie, key=lambda places: places[0])
