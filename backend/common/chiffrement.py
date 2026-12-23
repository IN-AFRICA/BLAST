import base64
import hashlib

from cryptography.fernet import Fernet
from django.conf import settings


def _fernet() -> Fernet:
    cle = hashlib.sha256(settings.CLE_CHIFFREMENT.encode()).digest()
    return Fernet(base64.urlsafe_b64encode(cle))


def chiffrer(texte: str) -> str:
    return _fernet().encrypt(texte.encode()).decode()


def dechiffrer(texte: str) -> str:
    return _fernet().decrypt(texte.encode()).decode()
