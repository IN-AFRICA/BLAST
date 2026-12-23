import html
import re
from email.utils import formataddr
from smtplib import (
    SMTPConnectError,
    SMTPException,
    SMTPHeloError,
    SMTPRecipientsRefused,
    SMTPResponseException,
    SMTPServerDisconnected,
)

from django.conf import settings
from django.core.mail import EmailMultiAlternatives, get_connection
from django.template.loader import render_to_string

from apps.templates.contenu import personnaliser_html, personnaliser_objet, texte_brut, VARIABLES
from apps.tracking import jetons

from .retours import ENTETE

_HREF = re.compile(r'href="(https?://[^"]+)"')

_EXEMPLE = {
    "prenom": "Aline",
    "nom": "Exemple",
    "entreprise": "Mines du Plateau",
    "poste": "Responsable des achats",
    "secteur": "Mines",
    "ville": "Kolwezi",
    "province": "Lualaba",
    "pays": "RD Congo",
}


class ServeurIndisponible(Exception):
    pass


class AdresseRefusee(Exception):
    pass


class EchecTemporaire(Exception):
    pass


def liens_a_suivre(corps: str) -> list[str]:
    urls = (html.unescape(url) for url in _HREF.findall(corps) if "{{" not in url)
    return list(dict.fromkeys(urls))


def _composer(message: dict, valeurs: dict, email: str, desabonnement: str, corps: str, pixel: str = ""):
    contexte = {
        "corps": personnaliser_html(corps, valeurs),
        "emetteur": settings.EXPEDITEUR_NOM,
        "adresse": settings.EXPEDITEUR_ADRESSE,
        "desabonnement": desabonnement,
        "pixel": pixel,
    }
    texte = texte_brut(personnaliser_html(message["html"], valeurs))
    pied = "\n".join(filter(None, [settings.EXPEDITEUR_NOM, settings.EXPEDITEUR_ADRESSE]))
    courriel = EmailMultiAlternatives(
        subject=personnaliser_objet(message["objet"], valeurs),
        body=f"{texte}\n\n{pied}\nSe désabonner : {desabonnement}\n",
        from_email=settings.EXPEDITEUR_EMAIL,
        to=[email],
        reply_to=[settings.CONTACT_EMAIL] if settings.CONTACT_EMAIL else None,
        headers={
            "From": formataddr((settings.EXPEDITEUR_NOM, settings.EXPEDITEUR_EMAIL)),
            "List-Unsubscribe": f"<{desabonnement}>",
            "List-Unsubscribe-Post": "List-Unsubscribe=One-Click",
        },
    )
    courriel.attach_alternative(render_to_string("courriel/campagne.html", contexte), "text/html")
    return courriel


def _transmettre(courriel, connexion) -> None:
    try:
        courriel.connection = connexion
        courriel.send()
    except SMTPRecipientsRefused as erreur:
        code, detail = next(iter(erreur.recipients.values()))
        _refuser(code, detail)
    except (SMTPServerDisconnected, SMTPConnectError, SMTPHeloError) as erreur:
        raise ServeurIndisponible(str(erreur)) from erreur
    except SMTPResponseException as erreur:
        if erreur.smtp_code == 421:
            raise ServeurIndisponible(str(erreur)) from erreur
        raise EchecTemporaire(str(erreur)) from erreur
    except SMTPException as erreur:
        raise EchecTemporaire(str(erreur)) from erreur
    except OSError as erreur:
        raise ServeurIndisponible(str(erreur)) from erreur


def _refuser(code: int, detail) -> None:
    texte = detail.decode(errors="replace") if isinstance(detail, bytes) else str(detail)
    # 550, 551 et 553 visent l’adresse ; les autres refus visent souvent l’expéditeur.
    if code in (550, 551, 553) and not re.search(r"\b5\.7\.\d+", texte):
        raise AdresseRefusee(f"{code} {texte}")
    raise EchecTemporaire(f"{code} {texte}")


def _ouvrir():
    connexion = get_connection()
    try:
        connexion.open()
    except (OSError, SMTPException) as erreur:
        raise ServeurIndisponible(str(erreur)) from erreur
    return connexion


def envoyer_test(message: dict, adresses: list[str]) -> None:
    connexion = _ouvrir()
    try:
        for adresse in adresses:
            valeurs = {**_EXEMPLE, "email": adresse}
            lien = f"{settings.URL_PUBLIQUE}/u/exemple"
            _transmettre(_composer(message, valeurs, adresse, lien, message["html"]), connexion)
    finally:
        connexion.close()


class Tournee:
    """Envoi d’un lot de messages sur une même connexion."""

    def __init__(self, campagne):
        self.message = campagne.message
        self.liens = dict(campagne.liens.values_list("url", "pk"))

    def __enter__(self):
        self.connexion = _ouvrir()
        return self

    def __exit__(self, *_):
        self.connexion.close()

    def _corps_suivi(self, destinataire_pk: int) -> str:
        def suivre(trouve: re.Match) -> str:
            lien = self.liens.get(html.unescape(trouve.group(1)))
            if lien is None:
                return trouve.group(0)
            return f'href="{jetons.url_clic(destinataire_pk, lien)}"'

        return _HREF.sub(suivre, self.message["html"])

    def envoyer(self, destinataire, contact) -> None:
        courriel = _composer(
            self.message,
            {champ: getattr(contact, champ) for champ in VARIABLES},
            destinataire.email,
            jetons.url_desabonnement(destinataire.pk),
            self._corps_suivi(destinataire.pk),
            jetons.url_pixel(destinataire.pk),
        )
        courriel.extra_headers[ENTETE] = jetons.marque(destinataire.pk)
        if settings.DOMAINE_RETOURS:
            courriel.from_email = jetons.adresse_retour(destinataire.pk)
        _transmettre(courriel, self.connexion)
