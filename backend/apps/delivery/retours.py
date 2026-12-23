import re
from email import policy
from email.message import EmailMessage
from email.parser import BytesParser

from apps.campaigns.models import Destinataire
from apps.contacts.models import Contact, Statut
from apps.contacts.services import bloquer_adresse
from apps.tracking import jetons

from .services import noter_plainte, noter_rebond

ENTETE = "X-Blast-Envoi"
_ENTETE = re.compile(rf"^{ENTETE}: *(\S+)".encode(), re.MULTILINE | re.IGNORECASE)


def traiter(adresse: str, contenu: bytes) -> str:
    """Retour arrivé sur l’adresse propre à un envoi."""
    return _noter(_destinataire(jetons.lire_adresse_retour(adresse)), contenu)


def traiter_message(contenu: bytes) -> str:
    """Retour arrivé dans la boîte d’envoi : l’en-tête du message d’origine dit de quel envoi il s’agit."""
    trouve = _ENTETE.search(contenu)
    marque = trouve.group(1).decode(errors="replace") if trouve else ""
    # Une demande de confirmation ne vient d’aucune campagne.
    if marque.startswith("c"):
        return _noter(jetons.contact_de("avis", marque[1:]), contenu)
    return _noter(_destinataire(jetons.lire_marque(marque)), contenu)


def _destinataire(pk: int | None) -> Destinataire | None:
    return Destinataire.objects.filter(pk=pk).first() if pk else None


def _noter(cible: Destinataire | Contact | None, contenu: bytes) -> str:
    if cible is None:
        return "ignore"
    message = BytesParser(policy=policy.default).parsebytes(contenu)
    genre = message.get_param("report-type", "")
    if genre == "feedback-report":
        if isinstance(cible, Contact):
            bloquer_adresse(cible.email, Statut.PLAINTE)
        else:
            noter_plainte(cible)
        return "plainte"
    if genre == "delivery-status" and (statut := _statut_definitif(message)):
        if isinstance(cible, Contact):
            bloquer_adresse(cible.email, Statut.REBOND)
        else:
            noter_rebond(cible, statut)
        return "rebond"
    return "ignore"


def _statut_definitif(message: EmailMessage) -> str | None:
    for partie in message.walk():
        if partie.get_content_type() != "message/delivery-status":
            continue
        for bloc in partie.get_payload():
            statut = str(bloc.get("Status", "")).strip()
            diagnostic = str(bloc.get("Diagnostic-Code", ""))
            if _definitif(statut, diagnostic):
                return f"{statut} {diagnostic}".strip()
    return None


def _definitif(statut: str, diagnostic: str) -> bool:
    # 5.7.x refuse l’expéditeur ou le contenu, pas l’adresse.
    if re.search(r"\b5\.7\.\d+", f"{statut} {diagnostic}"):
        return False
    # Exim, le serveur de cPanel, écrit 5.0.0 même après une simple attente trop longue.
    if statut == "5.0.0":
        return re.search(r"\b55[013]\b", diagnostic) is not None
    return statut.startswith("5.")
