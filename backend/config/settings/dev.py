from .base import *  # noqa: F403
from .base import BASE_DIR, REST_FRAMEWORK, env

DEBUG = True
SECRET_KEY = env("SECRET_KEY", default="developpement-seulement-ne-jamais-utiliser-en-production")
CLE_CHIFFREMENT = env("CLE_CHIFFREMENT", default=SECRET_KEY)
ALLOWED_HOSTS = ["localhost", "127.0.0.1", "10.0.2.2", "testserver"]

CORS_ALLOWED_ORIGIN_REGEXES = [r"^http://(localhost|127\.0\.0\.1):\d+$"]
COOKIE_SECURISE = False
EXIGER_DOMAINE_VERIFIE = env.bool("EXIGER_DOMAINE_VERIFIE", default=False)
ENVOIS_PAR_HEURE = env.int("ENVOIS_PAR_HEURE", default=0)

if "EMAIL_URL" not in env.ENVIRON:
    EMAIL_BACKEND = "django.core.mail.backends.filebased.EmailBackend"
    EMAIL_FILE_PATH = BASE_DIR / "courriels"

REST_FRAMEWORK = {**REST_FRAMEWORK, "DEFAULT_THROTTLE_RATES": {"connexion": None, "public": None}}
