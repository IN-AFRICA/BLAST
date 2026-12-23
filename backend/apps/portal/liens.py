import re
import uuid

from django.conf import settings
from django.core import signing

from common.chiffrement import chiffrer, dechiffrer

DUREE_SESSION = 30 * 60
DUREE_DEMANDE = 10 * 60

_LIEN = re.compile(r"/portail/d/([0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12})")


def _racine() -> str:
    return f"{settings.URL_PUBLIQUE}/portail/d/"


def url_document(reference) -> str:
    return f"{_racine()}{reference}"


def references_dans(corps: str) -> set[uuid.UUID]:
    return {uuid.UUID(reference) for reference in _LIEN.findall(corps)}


def _lire(usage: str, jeton: str, duree: int | None = None):
    try:
        return signing.loads(jeton, salt=f"blast.portail.{usage}", max_age=duree)
    except signing.BadSignature:
        return None


def signer_session(email: str) -> str:
    return signing.dumps(email, salt="blast.portail.session")


def lire_session(jeton: str) -> str | None:
    return _lire("session", jeton, DUREE_SESSION)


def signer_demande(email: str) -> str:
    return signing.dumps(chiffrer(email), salt="blast.portail.demande")


def lire_demande(jeton: str) -> str | None:
    email = _lire("demande", jeton, DUREE_DEMANDE)
    return email and dechiffrer(email)


def personnaliser(url: str, destinataire_pk: int) -> str:
    if not url.startswith(_racine()):
        return url
    return f"{url.partition('?')[0]}?p={signing.dumps(destinataire_pk, salt='blast.portail.destinataire')}"


def lire_destinataire(jeton: str) -> int | None:
    return _lire("destinataire", jeton)
