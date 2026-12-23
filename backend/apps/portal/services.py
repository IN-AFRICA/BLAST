import logging
import secrets
from datetime import datetime, timedelta
from pathlib import PurePath
from threading import Thread

from django.conf import settings
from django.core.mail import EmailMessage
from django.db import transaction
from django.db.models import F
from django.utils import timezone
from django.utils.crypto import constant_time_compare, salted_hmac

from apps.audit.models import Action
from apps.audit.services import noter
from apps.campaigns.models import Evenement, TypeEvenement
from common import fichiers
from common.chiffrement import chiffrer_octets, dechiffrer_octets
from common.erreurs import ErreurMetier

from . import selectors
from .models import CodeAcces, Document

TAILLE_MAX = 10 * 1024 * 1024
DUREE_CODE = timedelta(minutes=10)
ESSAIS_MAX = 5
CODES_MAX = 3
_FENETRE = timedelta(minutes=15)
_DOSSIER = "documents"
_OFFICE = "application/vnd.openxmlformats-officedocument"
_TYPES = {
    ".pdf": ("application/pdf", b"%PDF-"),
    ".png": ("image/png", b"\x89PNG\r\n\x1a\n"),
    ".jpg": ("image/jpeg", b"\xff\xd8\xff"),
    ".jpeg": ("image/jpeg", b"\xff\xd8\xff"),
    ".docx": (f"{_OFFICE}.wordprocessingml.document", b"PK\x03\x04"),
    ".xlsx": (f"{_OFFICE}.spreadsheetml.sheet", b"PK\x03\x04"),
    ".pptx": (f"{_OFFICE}.presentationml.presentation", b"PK\x03\x04"),
}
AFFICHABLES = {"application/pdf", "image/png", "image/jpeg"}

_journal = logging.getLogger(__name__)


@transaction.atomic
def ajouter(auteur, nom: str, fichier, expire_le: datetime | None) -> Document:
    if fichier.size > TAILLE_MAX:
        raise ErreurMetier("fichierTropGros", 413)
    chemin = PurePath(fichier.name)
    genre, signature = _TYPES.get(chemin.suffix.lower(), (None, b""))
    octets = fichier.read()
    if genre is None or not octets.startswith(signature):
        raise ErreurMetier("fichierRefuse", 400)
    document = Document.objects.create(
        nom=nom, fichier=chemin.name[-255:], type=genre, taille=len(octets), expire_le=expire_le
    )
    noter(auteur, Action.DOCUMENT_AJOUTE, nom)
    fichiers.ecrire(_DOSSIER, document.reference.hex, chiffrer_octets(octets))
    return document


@transaction.atomic
def modifier(auteur, document: Document, nom: str, expire_le: datetime | None) -> None:
    document.nom, document.expire_le = nom, expire_le
    document.save(update_fields=["nom", "expire_le"])
    noter(auteur, Action.DOCUMENT_MODIFIE, nom)


@transaction.atomic
def supprimer(auteur, document: Document) -> None:
    nom = document.reference.hex
    noter(auteur, Action.DOCUMENT_SUPPRIME, document.nom)
    document.delete()
    transaction.on_commit(lambda: fichiers.effacer(_DOSSIER, nom))


def _empreinte(email: str, code: str) -> str:
    return salted_hmac("blast.portail.code", f"{email}:{code}", algorithm="sha256").hexdigest()


def en_fond(tache) -> None:
    Thread(target=tache, daemon=True).start()


def demander_code(email: str) -> None:
    # Rien ne montre si l’adresse est connue, pas même le temps de réponse.
    CodeAcces.objects.filter(cree_le__lt=timezone.now() - _FENETRE).delete()
    if not selectors.documents_pour(email).exists():
        return
    if CodeAcces.objects.filter(email=email).count() >= CODES_MAX:
        return
    code = f"{secrets.randbelow(10**6):06}"
    CodeAcces.objects.create(email=email, empreinte=_empreinte(email, code))
    courriel = EmailMessage(
        f"{code} est votre code {settings.EXPEDITEUR_NOM}",
        f"Votre code pour ouvrir le document : {code}\n\n"
        "Il est valable 10 minutes. Si vous n’avez rien demandé, ignorez ce message.\n",
        None,
        [email],
    )
    en_fond(lambda: _expedier(courriel))


def _expedier(courriel: EmailMessage) -> None:
    try:
        courriel.send()
    except Exception:
        _journal.exception("Un code du portail n’est pas parti.")


def verifier_code(email: str, code: str) -> bool:
    recents = CodeAcces.objects.filter(email=email, cree_le__gt=timezone.now() - DUREE_CODE)
    dernier = recents.order_by("-id").first()
    if dernier is None:
        return False
    essai = CodeAcces.objects.filter(pk=dernier.pk, essais__lt=ESSAIS_MAX)
    if not essai.update(essais=F("essais") + 1):
        return False
    if not constant_time_compare(dernier.empreinte, _empreinte(email, code)):
        return False
    return CodeAcces.objects.filter(pk=dernier.pk).update(essais=ESSAIS_MAX, empreinte="") == 1


def consulter(email: str, document: Document) -> bytes | None:
    octets = fichiers.lire(_DOSSIER, document.reference.hex)
    if octets is None:
        return None
    if envoi := selectors.envoi_de(email, document):
        Evenement.objects.create(
            destinataire=envoi, type=TypeEvenement.CONSULTE, document=document, detail=document.nom
        )
    elif utilisateur := selectors.membre(email):
        noter(utilisateur, Action.DOCUMENT_CONSULTE, document.nom)
    return dechiffrer_octets(octets)
