import re

from django.conf import settings
from django.core import signing
from django.urls import reverse
from django.utils.crypto import constant_time_compare, salted_hmac

from apps.contacts.models import Contact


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


def _signature(usage: str, valeur: str) -> str:
    return salted_hmac(f"blast.{usage}", valeur, algorithm="sha256").hexdigest()


def pour_contact(usage: str, contact: Contact) -> str:
    """Ne vaut plus rien dès que le contact change d’adresse."""
    return f"{contact.pk}-{_signature(usage, f'{contact.pk}.{contact.email}')[:32]}"


def contact_de(usage: str, jeton: str) -> Contact | None:
    trouve = re.match(r"([0-9]{1,18})-", jeton)
    contact = Contact.objects.filter(pk=trouve.group(1)).first() if trouve else None
    return contact if contact and constant_time_compare(jeton, pour_contact(usage, contact)) else None


def url_confirmation(contact: Contact) -> str:
    return _url("confirmation", pour_contact("confirmation", contact))


def url_refus(contact: Contact) -> str:
    return _url("refus", pour_contact("refus", contact))


def _signature_retour(pk: int) -> str:
    return _signature("retour", str(pk))[:16]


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
