import base64
import hashlib

from cryptography.fernet import Fernet
from django.conf import settings


def _fernet() -> Fernet:
    cle = hashlib.sha256(settings.CLE_CHIFFREMENT.encode()).digest()
    return Fernet(base64.urlsafe_b64encode(cle))


def chiffrer_octets(octets: bytes) -> bytes:
    return _fernet().encrypt(octets)


def dechiffrer_octets(octets: bytes) -> bytes:
    return _fernet().decrypt(octets)


def chiffrer(texte: str) -> str:
    return chiffrer_octets(texte.encode()).decode()


def dechiffrer(texte: str) -> str:
    return dechiffrer_octets(texte.encode()).decode()
