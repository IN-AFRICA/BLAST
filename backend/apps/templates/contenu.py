import html
import re
from html.parser import HTMLParser

import nh3

VARIABLES = ("prenom", "nom", "entreprise", "poste", "secteur", "ville", "province", "pays", "email")

_VARIABLE = re.compile(r"\{\{\s*([^{}|]*?)\s*(?:\|([^{}]*))?\}\}")

_BALISES = {
    "a", "abbr", "b", "blockquote", "br", "center", "code", "div", "em", "h1", "h2", "h3", "h4",
    "h5", "h6", "hr", "i", "img", "li", "ol", "p", "pre", "s", "small", "span", "strong", "sub",
    "sup", "table", "tbody", "td", "tfoot", "th", "thead", "tr", "u", "ul",
}  # fmt: skip
_COMMUNS = {"style", "align", "title", "dir", "lang"}
_TABLE = {"width", "height", "bgcolor", "valign", "border", "cellpadding", "cellspacing"}
_ATTRIBUTS = {
    "*": _COMMUNS,
    "a": {"href"},
    "img": {"src", "alt", "width", "height"},
    "table": _TABLE,
    "td": _TABLE | {"colspan", "rowspan"},
    "th": _TABLE | {"colspan", "rowspan"},
    "tr": _TABLE,
}
_STYLES = {
    "background-color", "border", "border-bottom", "border-collapse", "border-color", "border-left",
    "border-radius", "border-right", "border-spacing", "border-style", "border-top", "border-width",
    "color", "display", "font-family", "font-size", "font-style", "font-weight", "height",
    "letter-spacing", "line-height", "list-style-type", "margin", "margin-bottom", "margin-left",
    "margin-right", "margin-top", "max-width", "min-width", "padding", "padding-bottom",
    "padding-left", "padding-right", "padding-top", "text-align", "text-decoration",
    "text-transform", "vertical-align", "width",
}  # fmt: skip


def nettoyer(corps: str) -> str:
    return nh3.clean(
        corps,
        tags=_BALISES,
        attributes=_ATTRIBUTS,
        filter_style_properties=_STYLES,
        url_schemes={"http", "https", "mailto", "tel"},
        link_rel=None,
        clean_content_tags={"script", "style", "title"},
    )


def variables_valides(texte: str) -> bool:
    if any(nom not in VARIABLES for nom, _ in _VARIABLE.findall(texte)):
        return False
    reste = _VARIABLE.sub("", texte)
    return "{{" not in reste and "}}" not in reste


def _remplacer(texte: str, valeurs: dict[str, str], proteger) -> str:
    def valeur(trouvee: re.Match) -> str:
        nom, defaut = trouvee.group(1), (trouvee.group(2) or "").strip()
        return proteger(valeurs.get(nom, "")) or defaut

    return _VARIABLE.sub(valeur, texte)


def personnaliser_objet(objet: str, valeurs: dict[str, str]) -> str:
    return " ".join(_remplacer(objet, valeurs, str).split())


def personnaliser_html(corps: str, valeurs: dict[str, str]) -> str:
    return _remplacer(corps, valeurs, html.escape)


class _Texte(HTMLParser):
    BLOCS = {"blockquote", "div", "h1", "h2", "h3", "h4", "h5", "h6", "hr", "ol", "p", "pre", "table", "ul"}

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.sortie: list[str] = []
        self.liens: list[tuple[str, int]] = []

    def handle_starttag(self, tag, attrs):
        attributs = dict(attrs)
        if tag in self.BLOCS:
            self.sortie.append("\n\n")
        elif tag in ("br", "tr"):
            self.sortie.append("\n")
        elif tag == "li":
            self.sortie.append("\n* ")
        elif tag == "img":
            self.sortie.append(attributs.get("alt") or "")
        elif tag == "a":
            self.liens.append((attributs.get("href") or "", len(self.sortie)))

    def handle_endtag(self, tag):
        if tag in self.BLOCS:
            self.sortie.append("\n\n")
        elif tag in ("td", "th"):
            self.sortie.append(" ")
        elif tag == "a" and self.liens:
            lien, debut = self.liens.pop()
            if lien and lien != "".join(self.sortie[debut:]).strip():
                self.sortie.append(f" ({lien})")

    def handle_data(self, data):
        self.sortie.append(re.sub(r"\s+", " ", data))


def texte_brut(corps: str) -> str:
    lecteur = _Texte()
    lecteur.feed(corps)
    lecteur.close()
    lignes = (re.sub(" +", " ", ligne).strip() for ligne in "".join(lecteur.sortie).split("\n"))
    return re.sub(r"\n{3,}", "\n\n", "\n".join(lignes)).strip()
