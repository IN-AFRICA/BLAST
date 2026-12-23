import hashlib
import secrets
from dataclasses import dataclass

from django.conf import settings
from django.contrib.auth.hashers import make_password
from django.contrib.auth.tokens import default_token_generator
from django.core import signing
from django.core.mail import send_mail
from django.db import transaction
from django.db.models import F
from django.urls import reverse
from django.utils import timezone
from django.utils.encoding import force_bytes
from django.utils.http import urlsafe_base64_encode

from apps.audit.models import Action
from apps.audit.services import noter
from common.chiffrement import chiffrer, dechiffrer
from common.erreurs import ErreurMetier
from common.texte import normaliser_email

from . import totp
from .droits import Role
from .models import Essais, Session, Utilisateur

_SEL_CODE = "blast.connexion.code"
_DUREE_CODE = 300


@dataclass(frozen=True)
class Jetons:
    utilisateur: Utilisateur
    acces: str
    renouvellement: str


def empreinte(jeton: str) -> str:
    return hashlib.sha256(jeton.encode()).hexdigest()


def _controler_essais(email: str) -> None:
    essais = Essais.objects.filter(email=email).first()
    if essais is None or essais.bloque_jusqua is None:
        return
    if essais.bloque_jusqua > timezone.now():
        raise ErreurMetier("tropDEssais", 429)
    essais.delete()


def _noter_echec(email: str) -> None:
    Essais.objects.get_or_create(email=email)
    Essais.objects.filter(email=email).update(echecs=F("echecs") + 1)
    Essais.objects.filter(email=email, echecs__gte=settings.ESSAIS_MAX).update(
        bloque_jusqua=timezone.now() + settings.DUREE_BLOCAGE
    )


def _valeurs_jetons() -> tuple[str, str, dict]:
    acces, renouvellement = secrets.token_urlsafe(32), secrets.token_urlsafe(32)
    maintenant = timezone.now()
    return (
        acces,
        renouvellement,
        {
            "acces": empreinte(acces),
            "acces_expire_le": maintenant + settings.DUREE_ACCES,
            "renouvellement": empreinte(renouvellement),
            "renouvellement_expire_le": maintenant + settings.DUREE_RENOUVELLEMENT,
        },
    )


def _ouvrir(utilisateur: Utilisateur) -> Jetons:
    Essais.objects.filter(email=utilisateur.email).delete()
    acces, renouvellement, valeurs = _valeurs_jetons()
    Session.objects.create(utilisateur=utilisateur, **valeurs)
    noter(utilisateur, Action.CONNEXION)
    return Jetons(utilisateur, acces, renouvellement)


def connecter(email: str, mot_de_passe: str) -> Jetons | str:
    email = normaliser_email(email)
    _controler_essais(email)
    utilisateur = Utilisateur.objects.filter(email=email, is_active=True).first()
    if utilisateur is None:
        make_password(mot_de_passe)
    if utilisateur is None or not utilisateur.check_password(mot_de_passe):
        _noter_echec(email)
        raise ErreurMetier("identifiantsInvalides", 401)
    if utilisateur.totp_actif:
        return signing.dumps(utilisateur.pk, salt=_SEL_CODE)
    return _ouvrir(utilisateur)


def verifier_code(jeton: str, code: str) -> Jetons:
    try:
        pk = signing.loads(jeton, salt=_SEL_CODE, max_age=_DUREE_CODE)
    except signing.BadSignature:
        raise ErreurMetier("jetonExpire", 401) from None
    utilisateur = Utilisateur.objects.filter(pk=pk, is_active=True, totp_actif=True).first()
    if utilisateur is None:
        raise ErreurMetier("jetonExpire", 401)
    _controler_essais(utilisateur.email)
    if not _consommer_code(utilisateur, code):
        _noter_echec(utilisateur.email)
        raise ErreurMetier("codeInvalide", 401)
    return _ouvrir(utilisateur)


def _consommer_code(utilisateur: Utilisateur, code: str) -> bool:
    pas = totp.pas_valide(dechiffrer(utilisateur.totp_secret), code)
    return pas is not None and bool(
        Utilisateur.objects.filter(pk=utilisateur.pk, totp_dernier_pas__lt=pas).update(totp_dernier_pas=pas)
    )


def renouveler(renouvellement: str) -> Jetons:
    ancien = empreinte(renouvellement)
    acces, nouveau, valeurs = _valeurs_jetons()
    renouvelee = Session.objects.filter(
        renouvellement=ancien,
        renouvellement_expire_le__gt=timezone.now(),
        utilisateur__is_active=True,
    ).update(**valeurs)
    if not renouvelee:
        raise ErreurMetier("sessionExpiree", 401)
    session = Session.objects.select_related("utilisateur").get(renouvellement=valeurs["renouvellement"])
    return Jetons(session.utilisateur, acces, nouveau)


def deconnecter(session: Session) -> None:
    session.delete()


def nettoyer_sessions() -> None:
    maintenant = timezone.now()
    Session.objects.filter(renouvellement_expire_le__lt=maintenant).delete()
    Essais.objects.filter(bloque_jusqua__lt=maintenant).delete()


def preparer_double_auth(utilisateur: Utilisateur) -> str:
    if utilisateur.totp_actif:
        raise ErreurMetier("dejaActive")
    secret = totp.nouveau_secret()
    utilisateur.totp_secret = chiffrer(secret)
    utilisateur.save(update_fields=["totp_secret"])
    return " ".join(secret[i : i + 4] for i in range(0, len(secret), 4))


def activer_double_auth(utilisateur: Utilisateur, code: str) -> None:
    if not utilisateur.totp_secret or not _consommer_code(utilisateur, code):
        raise ErreurMetier("codeInvalide", 400)
    Utilisateur.objects.filter(pk=utilisateur.pk).update(totp_actif=True)


def desactiver_double_auth(utilisateur: Utilisateur) -> None:
    Utilisateur.objects.filter(pk=utilisateur.pk).update(totp_actif=False, totp_secret="")


def _envoyer_lien(utilisateur: Utilisateur) -> None:
    lien = settings.URL_PUBLIQUE + reverse(
        "choisir-mot-de-passe",
        args=[
            urlsafe_base64_encode(force_bytes(utilisateur.pk)),
            default_token_generator.make_token(utilisateur),
        ],
    )
    send_mail(
        "Votre accès à Blast",
        f"Bonjour {utilisateur.nom},\n\n"
        f"Choisissez votre mot de passe pour vous connecter à Blast :\n{lien}\n\n"
        "Ce lien est valable 3 jours et ne sert qu’une fois.\n",
        None,
        [utilisateur.email],
    )


def inviter(auteur: Utilisateur, email: str, nom: str, role: Role) -> Utilisateur:
    email = normaliser_email(email)
    if Utilisateur.objects.filter(email=email).exists():
        raise ErreurMetier("compteExistant")
    with transaction.atomic():
        utilisateur = Utilisateur.objects.create_user(email, nom, role)
        noter(auteur, Action.UTILISATEUR_INVITE, email)
        _envoyer_lien(utilisateur)
    return utilisateur


def reinitialiser(auteur: Utilisateur, utilisateur: Utilisateur) -> None:
    noter(auteur, Action.UTILISATEUR_MODIFIE, utilisateur.email)
    _envoyer_lien(utilisateur)


@transaction.atomic
def modifier(auteur: Utilisateur, pk: int, role: Role, actif: bool) -> Utilisateur:
    if pk == auteur.pk:
        raise ErreurMetier("propreCompte")
    administrateurs = list(
        Utilisateur.objects.select_for_update()
        .filter(is_active=True, role=Role.ADMINISTRATEUR)
        .values_list("pk", flat=True)
    )
    if administrateurs == [pk] and (role != Role.ADMINISTRATEUR or not actif):
        raise ErreurMetier("dernierAdministrateur")
    utilisateur = Utilisateur.objects.get(pk=pk)
    utilisateur.role = role
    utilisateur.is_active = actif
    utilisateur.save(update_fields=["role", "is_active"])
    if not actif:
        utilisateur.sessions.all().delete()
    noter(auteur, Action.UTILISATEUR_MODIFIE, utilisateur.email)
    return utilisateur
