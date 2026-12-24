"""Prépare le zip à poser sur le serveur.

    cd frontend && flutter build web --release --wasm --no-web-resources-cdn
    cd ../backend && python paquet.py

Le code vient de la liste de Git : ni base locale, ni .env, ni documents.
"""

import gzip
import hashlib
import json
import re
import subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path, PurePosixPath
from zipfile import ZIP_DEFLATED, ZIP_STORED, ZipFile, ZipInfo

import brotli

RACINE = Path(__file__).resolve().parent
WEB = RACINE.parent / "frontend/build/web"
# Rien de ce qui sert aux essais : « demo » crée des comptes au mot de passe connu.
ECARTES = {"demo.py", "essais.py", "test.py", "paquet.py", ".gitignore"}
TEXTES = {".js", ".mjs", ".json", ".html", ".wasm", ".ttf", ".otf", ".bin", ".frag"}
# Le chargeur de Flutter est dans index.html ; wimp et webparagraph sont des essais de Flutter.
INUTILES = re.compile(
    r"(^|/)\.|\.(symbols|map)$|^flutter(_bootstrap|_service_worker)?\.js$|^version\.json$|^canvaskit/(wimp|webparagraph/)"
)
# Ces adresses ne changent pas : tout le reste va dans un dossier propre à la version.
FIXES = re.compile(r"^(index\.html|manifest\.json|favicon\.png|icons/.*)$")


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


def compresser(octets: bytes) -> dict[str, bytes]:
    return {".gz": gzip.compress(octets, 9, mtime=0), ".br": brotli.compress(octets)}


def accueil(html: str, dossier: str, polices: list[dict]) -> str:
    avance = ["assets/FontManifest.json", *(f"assets/{p['asset']}" for famille in polices for p in famille["fonts"])]
    for vide, plein in (
        ("const dossier = '';", f"const dossier = '{dossier}';"),
        ("const avance = [];", f"const avance = {json.dumps(avance)};"),
    ):
        if html.count(vide) != 1:
            raise SystemExit(f"index.html : « {vide} » introuvable.")
        html = html.replace(vide, plein)
    return html


def web() -> dict[str, bytes]:
    if not (WEB / "main.dart.wasm").is_file():
        raise SystemExit("Lancez d’abord flutter build web --release --wasm --no-web-resources-cdn.")
    noms = sorted(p.relative_to(WEB).as_posix() for p in WEB.rglob("*") if p.is_file())
    sources = {nom: (WEB / nom).read_bytes() for nom in noms if not INUTILES.search(nom)}

    empreinte = hashlib.sha256()
    for nom, octets in sources.items():
        empreinte.update(nom.encode() + hashlib.sha256(octets).digest())
    dossier = f"v/{empreinte.hexdigest()[:12]}/"
    polices = json.loads(sources["assets/FontManifest.json"])
    sources["index.html"] = accueil(sources["index.html"].decode(), dossier, polices).encode()

    fichiers = {f"web/{nom if FIXES.match(nom) else dossier + nom}": octets for nom, octets in sources.items()}
    textes = [n for n, o in fichiers.items() if len(o) > 1024 and (Path(n).suffix in TEXTES or n.endswith("/NOTICES"))]
    with ThreadPoolExecutor(4) as file:
        for nom, versions in zip(textes, file.map(compresser, [fichiers[n] for n in textes])):
            fichiers |= {nom + suffixe: octets for suffixe, octets in versions.items()}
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
            entree.compress_type = ZIP_STORED if nom.endswith((".gz", ".br")) else ZIP_DEFLATED
            archive.writestr(entree, octets)
        total = len(archive.namelist())
    print(f"{sortie} : {total} fichiers, {sortie.stat().st_size / 1e6:.1f} Mo")


if __name__ == "__main__":
    main()
