import logging
import time

from django.core.management.base import BaseCommand
from django.db import close_old_connections

from apps.campaigns import services

journal = logging.getLogger(__name__)


class Command(BaseCommand):
    help = "Envoie les campagnes sans Celery ni Redis, pour le développement."

    def add_arguments(self, parser):
        parser.add_argument("--intervalle", type=float, default=2.0)

    def handle(self, *args, intervalle, **options):
        self.stdout.write("Moteur d’envoi démarré. Ctrl+C pour arrêter.")
        try:
            while True:
                self.avancer()
                time.sleep(intervalle)
        except KeyboardInterrupt:
            self.stdout.write("Moteur arrêté.")

    def avancer(self):
        close_old_connections()
        try:
            services.demarrer_programmees()
            for pk in services.campagnes_dues():
                self.stdout.write(f"Campagne {pk} : envoi d’un lot")
                services.envoyer_lot(pk)
        except Exception:
            journal.exception("Le moteur continue après une erreur")
