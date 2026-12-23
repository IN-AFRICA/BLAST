import base64
import hashlib
import hmac
import secrets
import struct
import time

PAS = 30


def nouveau_secret() -> str:
    return base64.b32encode(secrets.token_bytes(20)).decode()


def code(secret: str, pas: int) -> str:
    empreinte = hmac.new(base64.b32decode(secret), struct.pack(">Q", pas), hashlib.sha1).digest()
    debut = empreinte[-1] & 0x0F
    nombre = struct.unpack(">I", empreinte[debut : debut + 4])[0] & 0x7FFFFFFF
    return f"{nombre % 1_000_000:06d}"


def pas_actuel() -> int:
    return int(time.time()) // PAS


def pas_valide(secret: str, propose: str) -> int | None:
    actuel = pas_actuel()
    for pas in (actuel, actuel - 1, actuel + 1):
        if hmac.compare_digest(code(secret, pas), propose):
            return pas
    return None
