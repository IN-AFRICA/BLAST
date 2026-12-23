from django.db.models import Q

from apps.contacts.models import Contact
from common.texte import simplifier

CHAMPS_CHOIX = {"secteur", "ville", "province", "pays", "categorie", "taille", "tag"}
CHAMPS_TEXTE = {"entreprise", "poste"}
LIAISONS = {"toutes", "auMoinsUne", "aucune"}
TOUS = {"liaison": "toutes", "regles": []}

_PROFONDEUR_MAX = 5
_REGLES_MAX = 100


class ReglesInvalides(ValueError):
    pass


def verifier(groupe) -> None:
    if _compter(groupe, 1) > _REGLES_MAX:
        raise ReglesInvalides("Trop de règles.")


def _compter(regle, profondeur: int) -> int:
    if not isinstance(regle, dict):
        raise ReglesInvalides("Règle illisible.")
    if set(regle) == {"liaison", "regles"}:
        if regle["liaison"] not in LIAISONS or profondeur > _PROFONDEUR_MAX:
            raise ReglesInvalides("Groupe invalide.")
        if not isinstance(regle["regles"], list) or not regle["regles"]:
            raise ReglesInvalides("Groupe vide.")
        return 1 + sum(_compter(enfant, profondeur + 1) for enfant in regle["regles"])
    if profondeur == 1 or set(regle) != {"champ", "valeurs"}:
        raise ReglesInvalides("Règle illisible.")
    valeurs = regle["valeurs"]
    if regle["champ"] not in CHAMPS_CHOIX | CHAMPS_TEXTE:
        raise ReglesInvalides("Champ inconnu.")
    if not isinstance(valeurs, list) or not 1 <= len(valeurs) <= 200:
        raise ReglesInvalides("Valeurs manquantes.")
    if not all(isinstance(v, str) and v.strip() and len(v) <= 200 for v in valeurs):
        raise ReglesInvalides("Valeur vide.")
    return 1


def compiler(regle: dict) -> Q:
    if "liaison" not in regle:
        return _condition(regle["champ"], regle["valeurs"])
    enfants = [compiler(enfant) for enfant in regle["regles"]]
    if regle["liaison"] == "toutes":
        return Q(*enfants)
    au_moins_une = Q(*enfants, _connector=Q.OR)
    return au_moins_une if regle["liaison"] == "auMoinsUne" else ~au_moins_une


def _condition(champ: str, valeurs: list[str]) -> Q:
    if champ == "tag":
        liens = Contact.tags.through.objects.filter(tag__nom__in=valeurs)
        return Q(pk__in=liens.values("contact_id"))
    if champ in CHAMPS_TEXTE:
        morceaux = [Q(**{f"{champ}_simple__contains": simplifier(valeur)}) for valeur in valeurs]
        return Q(*morceaux, _connector=Q.OR)
    return Q(**{f"{champ}__in": valeurs})
