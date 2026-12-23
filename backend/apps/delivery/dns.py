import dns.exception
import dns.resolver
from django.conf import settings


def attendus(nom: str) -> dict[str, tuple[str, str]]:
    return {
        "spf": (nom, f"v=spf1 ip4:{settings.SERVEUR_IP} -all"),
        "dkim": (
            f"{settings.DKIM_SELECTEUR}._domainkey.{nom}",
            f"v=DKIM1; k=rsa; p={settings.DKIM_CLE_PUBLIQUE}",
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
    cle_publique = settings.DKIM_CLE_PUBLIQUE
    spf = [t.split() for t in _textes(noms["spf"]) if t.lower().startswith("v=spf1")]
    return {
        "spf": len(spf) == 1 and f"ip4:{settings.SERVEUR_IP}" in spf[0],
        "dkim": bool(cle_publique)
        and any(f"p={cle_publique}" in t.replace(" ", "") for t in _textes(noms["dkim"])),
        "dmarc": any(t.upper().startswith("V=DMARC1") for t in _textes(noms["dmarc"])),
    }
