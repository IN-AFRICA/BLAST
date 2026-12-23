from django.core.management import call_command
from django.core.management.base import BaseCommand
from django.db import connection


class Command(BaseCommand):
    help = "Crée ou met à jour les tables."

    def handle(self, *args, **options):
        if connection.vendor == "mysql" and not connection.introspection.table_names():
            with connection.cursor() as curseur:
                curseur.execute("ALTER DATABASE CHARACTER SET utf8mb4 COLLATE utf8mb4_bin")
        call_command("migrate", interactive=False)
        call_command("createcachetable")
