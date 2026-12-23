import html
import re
from contextlib import contextmanager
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

from apps.contacts.models import BaseLegale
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


def _composer(objet: str, corps: str, email: str, desabonnement: str, corps_suivi: str = "", pixel: str = ""):
    contexte = {
        "corps": corps_suivi or corps,
        "emetteur": settings.EXPEDITEUR_NOM,
        "adresse": settings.EXPEDITEUR_ADRESSE,
        "desabonnement": desabonnement,
        "pixel": pixel,
    }
    pied = "\n".join(filter(None, [settings.EXPEDITEUR_NOM, settings.EXPEDITEUR_ADRESSE]))
    courriel = EmailMultiAlternatives(
        subject=objet,
        body=f"{texte_brut(corps)}\n\n{pied}\nSe désabonner : {desabonnement}\n",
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


@contextmanager
def connexion_ouverte():
    connexion = _ouvrir()
    try:
        yield connexion
    finally:
        connexion.close()


def envoyer_test(message: dict, adresses: list[str]) -> None:
    lien = f"{settings.URL_PUBLIQUE}/u/exemple"
    with connexion_ouverte() as connexion:
        for adresse in adresses:
            valeurs = {**_EXEMPLE, "email": adresse}
            objet = personnaliser_objet(message["objet"], valeurs)
            corps = personnaliser_html(message["html"], valeurs)
            _transmettre(_composer(objet, corps, adresse, lien), connexion)


def demander_confirmation(contact, connexion) -> None:
    # Une exception autorise à écrire, mais la personne n’a encore rien accepté.
    accepte = contact.consentements.filter(actuel=True, base=BaseLegale.CONSENTEMENT).exists()
    objet = "Confirmez votre inscription" if accepte else f"Recevoir les messages d’{settings.EXPEDITEUR_NOM} ?"
    contexte = {
        "accepte": accepte,
        "prenom": contact.prenom,
        "emetteur": settings.EXPEDITEUR_NOM,
        "lien": jetons.url_confirmation(contact),
    }
    corps = render_to_string("courriel/confirmation.html", contexte)
    courriel = _composer(objet, corps, contact.email, jetons.url_refus(contact))
    courriel.extra_headers[ENTETE] = f"c{jetons.pour_contact('avis', contact)}"
    _transmettre(courriel, connexion)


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
        valeurs = {champ: getattr(contact, champ) for champ in VARIABLES}
        courriel = _composer(
            personnaliser_objet(self.message["objet"], valeurs),
            personnaliser_html(self.message["html"], valeurs),
            destinataire.email,
            jetons.url_desabonnement(destinataire.pk),
            personnaliser_html(self._corps_suivi(destinataire.pk), valeurs),
            jetons.url_pixel(destinataire.pk),
        )
        courriel.extra_headers[ENTETE] = jetons.marque(destinataire.pk)
        if settings.DOMAINE_RETOURS:
            courriel.from_email = jetons.adresse_retour(destinataire.pk)
        _transmettre(courriel, self.connexion)
