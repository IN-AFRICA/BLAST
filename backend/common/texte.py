import unicodedata

from django.core.exceptions import ValidationError
from django.core.validators import validate_email


def simplifier(texte: str) -> str:
    decompose = unicodedata.normalize("NFD", texte.strip().lower())
    return "".join(c for c in decompose if not unicodedata.combining(c))


def normaliser_email(email: str) -> str:
    return email.strip().lower()


def email_valide(email: str) -> bool:
    try:
        validate_email(email)
    except ValidationError:
        return False
    return len(email) <= 254
