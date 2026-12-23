import re

import dns.exception
import dns.resolver
from django.conf import settings


def attendus(nom: str) -> dict[str, tuple[str, str]]:
    return {
        "spf": (nom, f"v=spf1 {settings.SPF_AUTORISE} ~all"),
        "dkim": (
            f"{settings.DKIM_SELECTEUR}._domainkey.{nom}",
            f"v=DKIM1; k=rsa; p={settings.DKIM_CLE_PUBLIQUE or '…'}",
        ),
        "dmarc": (f"_dmarc.{nom}", f"v=DMARC1; p=none; rua=mailto:dmarc@{nom}"),
    }


def _textes(nom: str) -> list[str]:
    try:
        reponses = dns.resolver.resolve(nom, "TXT", lifetime=5)
    except (dns.exception.DNSException, UnicodeError):
        return []
    return [b"".join(reponse.strings).decode(errors="replace") for reponse in reponses]


def controler(nom: str) -> dict[str, bool]:
    noms = {cle: enregistrement[0] for cle, enregistrement in attendus(nom).items()}
    cle_publique = re.escape(settings.DKIM_CLE_PUBLIQUE) or "[A-Za-z0-9+/]+"
    spf = [[m.removeprefix("+") for m in t.lower().split()] for t in _textes(noms["spf"]) if t.lower().startswith("v=spf1")]
    return {
        "spf": len(spf) == 1 and settings.SPF_AUTORISE.lower() in spf[0],
        "dkim": any(re.search(f"p={cle_publique}", t.replace(" ", "")) for t in _textes(noms["dkim"])),
        "dmarc": any(t.upper().startswith("V=DMARC1") for t in _textes(noms["dmarc"])),
    }
