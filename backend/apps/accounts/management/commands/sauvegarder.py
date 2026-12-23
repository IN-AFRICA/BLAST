import gzip
import os
import shutil
import sqlite3
import subprocess
from contextlib import closing
from pathlib import Path

from django.conf import settings
from django.core.management.base import BaseCommand, CommandError
from django.db import connection
from django.utils import timezone

GARDEES = 14


class Command(BaseCommand):
    help = "Copie la base dans FICHIERS_ROOT/sauvegardes et garde les dernières copies."

    def handle(self, *args, **options):
        dossier = Path(settings.FICHIERS_ROOT) / "sauvegardes"
        dossier.mkdir(mode=0o700, parents=True, exist_ok=True)
        base = f"base-{timezone.localtime():%Y%m%d-%H%M%S}"
        if connection.vendor == "sqlite":
            copie = self.sqlite(dossier / f"{base}.sqlite3")
        elif connection.vendor == "mysql":
            copie = self.mysql(dossier / f"{base}.sql.gz")
        else:
            raise CommandError("Utilisez les outils de ce serveur de base de données.")
        for ancienne in sorted(dossier.glob("base-*"))[:-GARDEES]:
            ancienne.unlink()
        self.stdout.write(f"Copie : {copie}")

    def sqlite(self, copie: Path) -> Path:
        with closing(sqlite3.connect(connection.settings_dict["NAME"])) as source, closing(sqlite3.connect(copie)) as cible:
            source.backup(cible)
        return copie

    def mysql(self, copie: Path) -> Path:
        outil = shutil.which("mariadb-dump") or shutil.which("mysqldump")
        if outil is None:
            raise CommandError("mysqldump est introuvable.")
        base = connection.settings_dict
        commande = [outil, "--single-transaction", "--no-tablespaces", "--user", base["USER"], "--host", base["HOST"]]
        if base["PORT"]:
            commande += ["--port", str(base["PORT"])]
        # Le mot de passe ne doit pas se voir dans la liste des processus.
        acces = {**os.environ, "MYSQL_PWD": base["PASSWORD"]}
        provisoire = copie.with_suffix(".tmp")
        with subprocess.Popen([*commande, base["NAME"]], stdout=subprocess.PIPE, env=acces) as copieur:
            with gzip.open(provisoire, "wb") as sortie:
                shutil.copyfileobj(copieur.stdout, sortie)
        if copieur.returncode:
            provisoire.unlink()
            raise CommandError("La copie de la base a échoué.")
        provisoire.replace(copie)
        return copie
