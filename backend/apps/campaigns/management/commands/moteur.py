import imaplib
import logging
import time

from django.conf import settings
from django.core.management.base import BaseCommand
from django.db import close_old_connections
from django.utils import timezone

from apps.accounts.services import nettoyer_sessions
from apps.campaigns import selectors, services
from apps.delivery import boite
from apps.delivery.confirmations import envoyer_demandes

journal = logging.getLogger(__name__)


class Command(BaseCommand):
    help = "Fait partir les demandes de confirmation, les campagnes programmées et les lots en attente."

    def add_arguments(self, parser):
        parser.add_argument("--intervalle", type=float, default=2.0, help="Secondes entre deux passages")
        parser.add_argument(
            "--duree",
            type=float,
            help="Pour cron : s’arrête après ces secondes, ou dès qu’il n’y a plus rien à faire d’ici là",
        )

    def handle(self, *args, intervalle, duree, **options):
        if duree is None:
            self.tourner(intervalle)
        else:
            self.passer(intervalle, duree)

    def tourner(self, intervalle: float) -> None:
        self.stdout.write("Moteur d’envoi démarré. Ctrl+C pour arrêter.")
        try:
            while True:
                close_old_connections()
                try:
                    self.avancer()
                except Exception:
                    journal.exception("Le moteur continue après une erreur")
                time.sleep(intervalle)
        except KeyboardInterrupt:
            self.stdout.write("Moteur arrêté.")

    def passer(self, intervalle: float, duree: float) -> None:
        fin = time.monotonic() + duree
        nettoyer_sessions()
        self.relever()
        while True:
            self.avancer()
            echeance = selectors.prochaine_echeance()
            if echeance is None:
                return
            attente = max(intervalle, (echeance - timezone.now()).total_seconds())
            if time.monotonic() + attente > fin:
                return
            time.sleep(attente)

    def relever(self) -> None:
        if not settings.LIRE_RETOURS:
            return
        try:
            boite.relever()
        except (OSError, imaplib.IMAP4.error):
            journal.exception("La boîte d’envoi n’a pas pu être lue")

    def avancer(self) -> None:
        services.demarrer_programmees()
        envoyer_demandes()
        for pk in services.campagnes_dues():
            services.envoyer_lot(pk)
