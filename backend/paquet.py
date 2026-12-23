"""Prépare le zip à poser sur le serveur.

    cd frontend && flutter build web --release --no-web-resources-cdn
    cd ../backend && python paquet.py

Le code vient de la liste de Git : ni base locale, ni .env, ni documents.
"""

import gzip
import re
import subprocess
from pathlib import Path, PurePosixPath
from zipfile import ZIP_DEFLATED, ZIP_STORED, ZipFile, ZipInfo

RACINE = Path(__file__).resolve().parent
WEB = RACINE.parent / "frontend/build/web"
# Rien de ce qui sert aux essais : « demo » crée des comptes au mot de passe connu.
ECARTES = {"demo.py", "essais.py", "test.py", "paquet.py", ".gitignore"}
TEXTES = {".js", ".mjs", ".json", ".html", ".wasm", ".ttf", ".otf", ".bin", ".frag"}


def code() -> dict[str, bytes]:
    commande = ["git", "ls-files", "--cached", "--others", "--exclude-standard", "-z", "."]
    noms = subprocess.run(commande, cwd=RACINE, capture_output=True, check=True, text=True, encoding="utf-8").stdout
    fichiers = {}
    for nom in filter(None, noms.split("\0")):
        chemin = PurePosixPath(nom)
        if chemin.name in ECARTES or chemin.suffix == ".md" or "tests" in chemin.parts:
            continue
        if not (RACINE / nom).is_file():
            continue
        fichiers[nom] = (RACINE / nom).read_bytes().replace(b"\r\n", b"\n")
    return fichiers


def web() -> dict[str, bytes]:
    if not (WEB / "index.html").is_file():
        raise SystemExit("Lancez d’abord flutter build web.")
    fichiers = {}
    for chemin in sorted(p for p in WEB.rglob("*") if p.is_file()):
        nom = chemin.relative_to(WEB).as_posix()
        if chemin.name.startswith((".", "skwasm", "wimp")) or chemin.suffix in {".symbols", ".map"}:
            continue
        octets = chemin.read_bytes()
        fichiers[f"web/{nom}"] = octets
        if chemin.suffix in TEXTES and len(octets) > 1024:
            fichiers[f"web/{nom}.gz"] = gzip.compress(octets, 9, mtime=0)
    return fichiers


def main() -> None:
    pubspec = (RACINE.parent / "frontend/pubspec.yaml").read_text(encoding="utf-8")
    version = re.search(r"^version: ([\d.]+)", pubspec, re.M).group(1)
    sortie = RACINE.parent / f"blast-{version}.zip"
    with ZipFile(sortie, "w") as archive:
        for nom, octets in {**code(), **web()}.items():
            entree = ZipInfo(nom, (2026, 1, 1, 0, 0, 0))
            entree.external_attr = 0o100644 << 16
            entree.create_system = 3
            entree.compress_type = ZIP_STORED if nom.endswith(".gz") else ZIP_DEFLATED
            archive.writestr(entree, octets)
        total = len(archive.namelist())
    print(f"{sortie} : {total} fichiers, {sortie.stat().st_size / 1e6:.1f} Mo")


if __name__ == "__main__":
    main()
