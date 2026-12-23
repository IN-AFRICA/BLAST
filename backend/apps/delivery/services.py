from django.conf import settings
from django.db import IntegrityError, transaction
from django.utils import timezone

from apps.audit.models import Action
from apps.audit.services import noter
from apps.campaigns.models import Destinataire, EtatEnvoi, Evenement, TypeEvenement
from apps.contacts.models import Statut
from apps.contacts.services import bloquer_adresse
from common.erreurs import ErreurMetier

from . import dns
from .models import Domaine


def expediteur_autorise() -> bool:
    if not settings.EXIGER_DOMAINE_VERIFIE:
        return True
    domaine = settings.EXPEDITEUR_EMAIL.rpartition("@")[2].lower()
    return Domaine.objects.filter(nom=domaine, spf=True, dkim=True, dmarc=True).exists()


def ajouter_domaine(auteur, nom: str) -> Domaine:
    try:
        with transaction.atomic():
            domaine = Domaine.objects.create(nom=nom)
            noter(auteur, Action.DOMAINE_AJOUTE, nom)
    except IntegrityError:
        raise ErreurMetier("domaineExistant") from None
    return domaine


def verifier_domaine(domaine: Domaine) -> Domaine:
    for champ, valide in dns.controler(domaine.nom).items():
        setattr(domaine, champ, valide)
    domaine.controle_le = timezone.now()
    domaine.save()
    return domaine


@transaction.atomic
def supprimer_domaine(auteur, domaine: Domaine) -> None:
    noter(auteur, Action.DOMAINE_SUPPRIME, domaine.nom)
    domaine.delete()


@transaction.atomic
def noter_rebond(destinataire: Destinataire, detail: str) -> None:
    a_noter = Destinataire.objects.filter(pk=destinataire.pk).exclude(etat=EtatEnvoi.REBOND)
    if not a_noter.update(etat=EtatEnvoi.REBOND, traite_le=timezone.now()):
        return
    Evenement.objects.create(destinataire=destinataire, type=TypeEvenement.REBOND, detail=detail[:500])
    bloquer_adresse(destinataire.email, Statut.REBOND)


@transaction.atomic
def noter_plainte(destinataire: Destinataire) -> None:
    Destinataire.objects.filter(pk=destinataire.pk, plainte_le=None).update(plainte_le=timezone.now())
    Evenement.objects.create(destinataire=destinataire, type=TypeEvenement.PLAINTE)
    bloquer_adresse(destinataire.email, Statut.PLAINTE)
