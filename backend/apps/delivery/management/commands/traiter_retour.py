import sys

from django.core.management.base import BaseCommand

from apps.delivery.retours import traiter


class Command(BaseCommand):
    help = "Lit un rebond ou une plainte sur l’entrée standard (transport pipe de Postfix)."

    def add_arguments(self, parser):
        parser.add_argument("adresse", help="Adresse de retour qui a reçu le message")

    def handle(self, *args, adresse, **options):
        self.stdout.write(traiter(adresse, sys.stdin.buffer.read()))
