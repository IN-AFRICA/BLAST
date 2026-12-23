import imaplib
from smtplib import SMTPException

from django.conf import settings
from django.core.mail import get_connection, send_mail
from django.core.management.base import BaseCommand, CommandError

from apps.delivery import boite
from apps.delivery.models import Domaine
from apps.delivery.services import verifier_domaine


class Command(BaseCommand):
    help = "Contrôle la boîte d’envoi et le domaine de l’expéditeur."

    def add_arguments(self, parser):
        parser.add_argument("--envoyer", metavar="ADRESSE", help="Envoie aussi un message d’essai")

    def handle(self, *args, envoyer, **options):
        resultats = [self.controler("Envoi", self.envoi, envoyer)]
        if settings.LIRE_RETOURS:
            resultats.append(self.controler("Lecture de la boîte", boite.relever))
        resultats.append(self.controler("Domaine", self.domaine))
        if not all(resultats):
            raise CommandError("Les e-mails ne sont pas prêts.")

    def controler(self, nom: str, action, *args) -> bool:
        try:
            action(*args)
        except (OSError, SMTPException, imaplib.IMAP4.error, CommandError) as erreur:
            self.stdout.write(self.style.ERROR(f"À VOIR  {nom} : {erreur}"))
            return False
        self.stdout.write(f"OK      {nom}")
        return True

    def envoi(self, adresse: str | None) -> None:
        with get_connection() as connexion:
            if adresse:
                send_mail("Essai de Blast", "L’envoi fonctionne.", None, [adresse], connection=connexion)

    def domaine(self) -> None:
        nom = settings.EXPEDITEUR_EMAIL.rpartition("@")[2].lower()
        domaine = verifier_domaine(Domaine.objects.get_or_create(nom=nom)[0])
        manquants = [cle.upper() for cle in ("spf", "dkim", "dmarc") if not getattr(domaine, cle)]
        if manquants:
            raise CommandError(f"{nom}, il manque {', '.join(manquants)}")
