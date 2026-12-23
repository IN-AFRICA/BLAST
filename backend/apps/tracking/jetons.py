import re

from django.conf import settings
from django.core import signing
from django.urls import reverse
from django.utils.crypto import constant_time_compare, salted_hmac


def _signer(usage: str) -> signing.Signer:
    return signing.Signer(salt=f"blast.suivi.{usage}")


def _url(nom: str, jeton: str) -> str:
    return settings.URL_PUBLIQUE + reverse(nom, args=[jeton])


def url_desabonnement(destinataire_pk: int) -> str:
    return _url("desabonnement", _signer("desabonnement").sign(destinataire_pk))


def url_pixel(destinataire_pk: int) -> str:
    return _url("ouverture", _signer("ouverture").sign(destinataire_pk))


def url_clic(destinataire_pk: int, lien_pk: int) -> str:
    return _url("clic", _signer("clic").sign(f"{destinataire_pk}.{lien_pk}"))


def lire(usage: str, jeton: str) -> list[int] | None:
    try:
        return [int(partie) for partie in _signer(usage).unsign(jeton).split(".")]
    except (signing.BadSignature, ValueError):
        return None


def _signature_retour(pk: int) -> str:
    return salted_hmac("blast.retour", str(pk), algorithm="sha256").hexdigest()[:16]


def marque(destinataire_pk: int) -> str:
    """Reconnaît un message quand il revient."""
    return f"{destinataire_pk}-{_signature_retour(destinataire_pk)}"


def lire_marque(texte: str) -> int | None:
    trouve = re.fullmatch(r"(\d{1,18})-([0-9a-f]{16})", texte)
    if trouve is None:
        return None
    pk = int(trouve.group(1))
    return pk if constant_time_compare(trouve.group(2), _signature_retour(pk)) else None


def adresse_retour(destinataire_pk: int) -> str:
    return f"retour-{marque(destinataire_pk)}@{settings.DOMAINE_RETOURS}"


def lire_adresse_retour(adresse: str) -> int | None:
    nom = adresse.strip().lower().partition("@")[0]
    return lire_marque(nom.removeprefix("retour-")) if nom.startswith("retour-") else None
