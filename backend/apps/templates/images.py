from io import BytesIO

from django.conf import settings
from django.db import transaction
from PIL import Image as Pillow
from PIL import ImageOps

from common import fichiers
from common.erreurs import ErreurMetier

from .models import Image

TAILLE_MAX = 10 * 1024 * 1024
PIXELS_MAX = 50_000_000
COTE_MAX = 1280
_DOSSIER = "images"


def _alleger(fichier) -> tuple[str, bytes]:
    """Refait l’image : plus légère, et sans les données de l’appareil photo."""
    try:
        with Pillow.open(fichier, formats=("PNG", "JPEG", "WEBP")) as source:
            if source.width * source.height > PIXELS_MAX:
                raise ErreurMetier("fichierTropGros", 413)
            image = ImageOps.exif_transpose(source)
            image.thumbnail((COTE_MAX, COTE_MAX * 2))
            sortie = BytesIO()
            if image.has_transparency_data:
                image.convert("RGBA").save(sortie, "PNG", optimize=True)
                return "image/png", sortie.getvalue()
            image.convert("RGB").save(sortie, "JPEG", quality=82, optimize=True, progressive=True)
            return "image/jpeg", sortie.getvalue()
    except (OSError, SyntaxError, ValueError, Pillow.DecompressionBombError):
        raise ErreurMetier("fichierRefuse", 400) from None


@transaction.atomic
def ajouter(fichier) -> str:
    if fichier.size > TAILLE_MAX:
        raise ErreurMetier("fichierTropGros", 413)
    genre, octets = _alleger(fichier)
    image = Image.objects.create(type=genre)
    fichiers.ecrire(_DOSSIER, image.reference.hex, octets)
    return f"{settings.URL_PUBLIQUE}/i/{image.reference}"


def lire(reference) -> tuple[str, bytes] | None:
    image = Image.objects.filter(reference=reference).first()
    octets = fichiers.lire(_DOSSIER, image.reference.hex) if image else None
    return (image.type, octets) if octets else None
