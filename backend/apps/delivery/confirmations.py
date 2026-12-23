from datetime import timedelta

from django.db.models import F
from django.utils import timezone

from apps.contacts.models import Contact, Statut
from apps.contacts.selectors import confirmations_prevues
from apps.contacts.services import bloquer_adresse

from . import expedition, quota
from .services import expediteur_autorise

ESSAIS_MAX = 3
_LOT = 50
_NOUVEL_ESSAI = timedelta(hours=1)
_ATTENTE = timedelta(minutes=5)


def envoyer_demandes() -> None:
    dues = confirmations_prevues().filter(confirmation_prevue_le__lte=timezone.now())
    if not dues.exists():
        return
    if not expediteur_autorise():
        dues.update(confirmation_prevue_le=timezone.now() + _ATTENTE)
        return
    places, liberation = quota.places_confirmations()
    if places == 0:
        dues.update(confirmation_prevue_le=liberation)
        return
    lot = _LOT if places is None else min(_LOT, places)
    pks = list(dues.order_by("confirmation_prevue_le", "pk").values_list("pk", flat=True)[:lot])
    try:
        with expedition.connexion_ouverte() as connexion:
            for pk in pks:
                _demander(pk, connexion)
    except expedition.ServeurIndisponible:
        dues.update(confirmation_prevue_le=timezone.now() + _ATTENTE)


def _demander(pk: int, connexion) -> None:
    contact = confirmations_prevues().filter(pk=pk).first()
    if contact is None:
        return
    # Réservé avant l’envoi : après une coupure, mieux vaut un oubli qu’un doublon.
    lui = Contact.objects.filter(pk=pk)
    reserve = lui.filter(confirmation_prevue_le=contact.confirmation_prevue_le).update(
        confirmation_prevue_le=None,
        confirmation_demandee_le=timezone.now(),
        confirmation_essais=F("confirmation_essais") + 1,
    )
    if not reserve:
        return
    try:
        expedition.demander_confirmation(contact, connexion)
    except expedition.AdresseRefusee:
        bloquer_adresse(contact.email, Statut.REBOND)
    except expedition.EchecTemporaire:
        encore = contact.confirmation_essais + 1 < ESSAIS_MAX
        lui.update(
            confirmation_prevue_le=timezone.now() + _NOUVEL_ESSAI if encore else None,
            confirmation_demandee_le=contact.confirmation_demandee_le,
        )
    except expedition.ServeurIndisponible:
        lui.update(
            confirmation_prevue_le=timezone.now() + _ATTENTE,
            confirmation_demandee_le=contact.confirmation_demandee_le,
            confirmation_essais=contact.confirmation_essais,
        )
        raise
