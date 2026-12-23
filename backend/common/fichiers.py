import os
from pathlib import Path

from django.conf import settings


def _chemin(dossier: str, nom: str) -> Path:
    return Path(settings.FICHIERS_ROOT) / dossier / nom


def ecrire(dossier: str, nom: str, octets: bytes) -> None:
    chemin = _chemin(dossier, nom)
    chemin.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    provisoire = chemin.with_suffix(".tmp")
    provisoire.write_bytes(octets)
    os.replace(provisoire, chemin)


def lire(dossier: str, nom: str) -> bytes | None:
    try:
        return _chemin(dossier, nom).read_bytes()
    except FileNotFoundError:
        return None


def effacer(dossier: str, nom: str) -> None:
    _chemin(dossier, nom).unlink(missing_ok=True)
