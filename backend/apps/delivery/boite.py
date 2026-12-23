import imaplib
import ssl
from datetime import timedelta

from django.conf import settings
from django.utils import timezone

from .retours import traiter_message

_VU = "BlastLu"
_JOURS = 14
_PAR_PASSAGE = 200
_MOIS = "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split()


def relever() -> int:
    """Lit les avis de non-remise arrivés dans la boîte d’envoi.

    Les autres messages ne sont pas lus, et aucun n’est marqué comme lu ni supprimé.
    """
    contexte = ssl.create_default_context()
    with imaplib.IMAP4_SSL(settings.EMAIL_HOST, ssl_context=contexte, timeout=settings.EMAIL_TIMEOUT) as boite:
        boite.login(settings.EMAIL_HOST_USER, settings.EMAIL_HOST_PASSWORD)
        boite.select("INBOX")
        depuis = timezone.now() - timedelta(days=_JOURS)
        date = f"{depuis.day:02d}-{_MOIS[depuis.month - 1]}-{depuis.year}"
        criteres = ["UNKEYWORD", _VU, "SINCE", date, "HEADER", "Content-Type", "multipart/report"]
        _, trouves = boite.uid("SEARCH", *criteres)
        rebonds = 0
        for uid in (trouves[0] or b"").split()[:_PAR_PASSAGE]:
            _, parties = boite.uid("FETCH", uid, "(BODY.PEEK[])")
            contenu = next((p[1] for p in parties if isinstance(p, tuple)), b"")
            rebonds += traiter_message(contenu) == "rebond"
            boite.uid("STORE", uid, "+FLAGS.SILENT", f"({_VU})")
        return rebonds
