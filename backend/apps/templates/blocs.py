import html
import re

from drf_spectacular.types import OpenApiTypes
from drf_spectacular.utils import extend_schema_field
from rest_framework import serializers

from apps.portal.liens import references_dans, url_document
from apps.portal.models import Document

from .contenu import nettoyer, variables_valides

BLOCS_MAX = 100
_ADRESSE = re.compile(r"(https?://|mailto:|tel:)[^\s/]\S*")
_MARQUES = re.compile(
    r"\*\*(?=\S)(?P<gras>.+?)(?<=\S)\*\*(?!\*)"
    r"|(?<!\*)\*(?=[^\s*])(?P<italique>(?:[^*\n]|\*\*[^*\n]+\*\*)+?)(?<=\S)\*(?!\*)"
    r"|\[(?P<lien>[^\[\]\n]+)\]\((?P<cible>(?:https?://|mailto:|tel:)[^\s()]+)\)"
    r"|(?P<variable>\{\{[^{}]*\}\})"
)
_ALIGNEMENTS = {"gauche": "left", "centre": "center", "droite": "right"}
_BOUTON = (
    "display: inline-block; padding: 12px 28px; background-color: #004AAD; color: #FFFFFF; "
    "font-weight: 600; text-decoration: none; border-radius: 24px"
)


def _apercu(champ) -> bool:
    """Dans un aperçu, un bloc incomplet n’empêche pas de voir les autres."""
    return champ.context.get("apercu", False)


class TexteField(serializers.CharField):
    def __init__(self, **options):
        super().__init__(**{"max_length": 20_000, "default": "", "allow_blank": True, **options})

    def to_internal_value(self, donnee):
        texte = super().to_internal_value(donnee)
        if not _apercu(self) and not variables_valides(texte):
            raise serializers.ValidationError("Variable inconnue ou accolades mal fermées.")
        return texte


class LienField(serializers.CharField):
    def __init__(self, **options):
        super().__init__(max_length=2000, default="", allow_blank=True, **options)

    def to_internal_value(self, donnee):
        lien = super().to_internal_value(donnee)
        if not _apercu(self) and not _ADRESSE.fullmatch(lien):
            raise serializers.ValidationError("Adresse non valide.")
        return lien


class _Aligne(serializers.Serializer):
    alignement = serializers.ChoiceField(list(_ALIGNEMENTS), default="gauche")


class TitreSerializer(_Aligne):
    texte = TexteField(max_length=500)
    niveau = serializers.ChoiceField([1, 2], default=1)


class TexteSerializer(_Aligne):
    texte = TexteField()


class BoutonSerializer(_Aligne):
    texte = TexteField(max_length=100)
    lien = LienField()

    def validate(self, bloc):
        if not _apercu(self) and not (bloc["texte"] and bloc["lien"]):
            raise serializers.ValidationError("Bouton incomplet.")
        return bloc


class ImageSerializer(_Aligne):
    image = LienField()
    description = serializers.CharField(max_length=300, allow_blank=True, default="")
    lien = LienField()
    largeur = serializers.ChoiceField([25, 50, 75, 100], default=100)


class DuoSerializer(serializers.Serializer):
    image = LienField()
    description = serializers.CharField(max_length=300, allow_blank=True, default="")
    titre = TexteField(max_length=500)
    texte = TexteField()
    image_a_droite = serializers.BooleanField(default=False)


class DocumentSerializer(_Aligne):
    texte = TexteField(max_length=100)
    document = serializers.CharField(max_length=36, allow_blank=True, default="")

    def validate(self, bloc):
        if not _apercu(self) and not (bloc["texte"] and self._existe(bloc["document"])):
            raise serializers.ValidationError("Document à choisir.")
        return bloc

    def _existe(self, reference: str) -> bool:
        return Document.objects.filter(reference__in=references_dans(url_document(reference))).exists()


class EspaceSerializer(serializers.Serializer):
    hauteur = serializers.ChoiceField([16, 32, 48], default=32)


_TYPES = {
    "titre": TitreSerializer,
    "texte": TexteSerializer,
    "bouton": BoutonSerializer,
    "image": ImageSerializer,
    "duo": DuoSerializer,
    "document": DocumentSerializer,
    "separateur": serializers.Serializer,
    "espace": EspaceSerializer,
}


@extend_schema_field(OpenApiTypes.OBJECT)
class BlocField(serializers.Field):
    def to_internal_value(self, donnee):
        genre = donnee.get("type") if isinstance(donnee, dict) else None
        if not isinstance(genre, str) or genre not in _TYPES:
            raise serializers.ValidationError("Bloc inconnu.")
        serializer = _TYPES[genre](data=donnee, context=self.context)
        serializer.is_valid(raise_exception=True)
        return {"type": genre, **serializer.validated_data}

    def to_representation(self, bloc):
        return bloc


class BlocsField(serializers.ListField):
    child = BlocField()

    def __init__(self, **options):
        super().__init__(min_length=1, max_length=BLOCS_MAX, **options)


def _enrichir(texte: str) -> str:
    """Même règle que l’éditeur de l’application."""
    sortie, fin = [], 0
    for m in _MARQUES.finditer(texte):
        sortie.append(html.escape(texte[fin : m.start()]))
        fin = m.end()
        match m.lastgroup:
            case "gras":
                sortie.append(f"<strong>{_enrichir(m['gras'])}</strong>")
            case "italique":
                sortie.append(f"<em>{_enrichir(m['italique'])}</em>")
            case "cible":
                cible = html.escape(m["cible"])
                sortie.append(f'<a href="{cible}" style="color: #004AAD">{_enrichir(m["lien"])}</a>')
            case _:
                sortie.append(html.escape(m[0]))
    return "".join(sortie) + html.escape(texte[fin:])


def _paragraphes(texte: str, alignement: str = "left") -> str:
    sortie = []
    for bloc in re.split(r"\n\s*\n", texte.strip()) if texte.strip() else []:
        lignes = bloc.split("\n")
        while lignes:
            puces = lignes[0].startswith("- ")
            fin = next((i for i, ligne in enumerate(lignes) if ligne.startswith("- ") != puces), len(lignes))
            groupe, lignes = lignes[:fin], lignes[fin:]
            if puces:
                elements = "".join(f"<li>{_enrichir(ligne[2:].strip())}</li>" for ligne in groupe)
                sortie.append(f'<ul style="margin: 0 0 16px; padding-left: 24px">{elements}</ul>')
            else:
                corps = "<br>".join(_enrichir(ligne) for ligne in groupe)
                sortie.append(f'<p style="margin: 0 0 16px; text-align: {alignement}">{corps}</p>')
    return "\n".join(sortie)


def _titre(texte: str, taille: int, alignement: str = "left", balise: str = "h2") -> str:
    if not texte.strip():
        return ""
    style = f"margin: 0 0 12px; font-size: {taille}px; line-height: 1.25; text-align: {alignement}"
    return f'<{balise} style="{style}">{_enrichir(texte)}</{balise}>'


def _lien_bouton(texte: str, lien: str, alignement: str) -> str:
    return (
        f'<p style="margin: 8px 0 24px; text-align: {alignement}">'
        f'<a href="{html.escape(lien)}" style="{_BOUTON}">{html.escape(texte)}</a></p>'
    )


def _image(url: str, description: str, largeur: str = "100%") -> str:
    return (
        f'<img src="{html.escape(url)}" alt="{html.escape(description)}" width="{largeur}" '
        f'style="display: inline-block; width: {largeur}; max-width: 100%; height: auto; border-radius: 12px">'
    )


def _duo(bloc: dict) -> str:
    texte = _titre(bloc["titre"], 18, balise="h3") + _paragraphes(bloc["texte"])
    if not bloc["image"]:
        return texte
    ecart = "left" if bloc["image_a_droite"] else "right"
    image = _image(bloc["image"], bloc["description"])
    cellules = [
        f'<td width="40%" valign="top" style="width: 40%; padding-{ecart}: 16px">{image}</td>',
        f'<td valign="top">{texte}</td>',
    ]
    if bloc["image_a_droite"]:
        cellules.reverse()
    return (
        '<table width="100%" cellpadding="0" cellspacing="0" border="0" style="width: 100%; margin: 0 0 16px">'
        f"<tr>{''.join(cellules)}</tr></table>"
    )


def _rendre_bloc(bloc: dict) -> str:
    alignement = _ALIGNEMENTS[bloc.get("alignement", "gauche")]
    match bloc["type"]:
        case "titre":
            grand = bloc["niveau"] == 1
            return _titre(bloc["texte"], 28 if grand else 20, alignement, "h1" if grand else "h2")
        case "texte":
            return _paragraphes(bloc["texte"], alignement)
        case "bouton":
            return _lien_bouton(bloc["texte"], bloc["lien"], alignement)
        case "document":
            return _lien_bouton(bloc["texte"], url_document(bloc["document"]), alignement)
        case "image":
            if not bloc["image"]:
                return ""
            image = _image(bloc["image"], bloc["description"], f"{bloc['largeur']}%")
            if bloc["lien"]:
                image = f'<a href="{html.escape(bloc["lien"])}">{image}</a>'
            return f'<p style="margin: 0 0 16px; text-align: {alignement}">{image}</p>'
        case "duo":
            return _duo(bloc)
        case "separateur":
            return '<hr style="border: 0; border-top: 1px solid #D9DEE3; margin: 24px 0">'
        case "espace":
            hauteur = bloc["hauteur"]
            return f'<div style="height: {hauteur}px; line-height: {hauteur}px; font-size: 1px">&nbsp;</div>'


def rendre(blocs: list[dict]) -> str:
    return nettoyer("\n".join(filter(None, map(_rendre_bloc, blocs))))
