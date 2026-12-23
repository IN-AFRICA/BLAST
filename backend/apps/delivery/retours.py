from email import policy
from email.message import EmailMessage
from email.parser import BytesParser

from apps.campaigns.models import Destinataire
from apps.tracking import jetons

from .services import noter_plainte, noter_rebond


def traiter(adresse: str, contenu: bytes) -> str:
    pk = jetons.lire_adresse_retour(adresse)
    destinataire = Destinataire.objects.filter(pk=pk).first() if pk else None
    if destinataire is None:
        return "ignore"
    message = BytesParser(policy=policy.default).parsebytes(contenu)
    genre = message.get_param("report-type", "")
    if genre == "feedback-report":
        noter_plainte(destinataire)
        return "plainte"
    if genre == "delivery-status" and (statut := _statut_definitif(message)):
        noter_rebond(destinataire, statut)
        return "rebond"
    return "ignore"


def _statut_definitif(message: EmailMessage) -> str | None:
    for partie in message.walk():
        if partie.get_content_type() != "message/delivery-status":
            continue
        for bloc in partie.get_payload():
            statut = str(bloc.get("Status", "")).strip()
            # 5.7.x refuse l’expéditeur ou le contenu, pas l’adresse.
            if statut.startswith("5.") and not statut.startswith("5.7."):
                return f"{statut} {bloc.get('Diagnostic-Code', '')}".strip()
    return None
