from common.web import entetes

from .base import *  # noqa: F403
from .base import BASE_DIR, MIDDLEWARE, env

SECRET_KEY = env("SECRET_KEY")
CLE_CHIFFREMENT = env("CLE_CHIFFREMENT")

SECURE_PROXY_SSL_HEADER = ("HTTP_X_FORWARDED_PROTO", "https")
SECURE_SSL_REDIRECT = True
SECURE_HSTS_SECONDS = 365 * 24 * 3600
SECURE_HSTS_INCLUDE_SUBDOMAINS = True
SECURE_HSTS_PRELOAD = True
CSRF_COOKIE_SECURE = True

# L’application web, posée ici par paquet.py.
MIDDLEWARE = [MIDDLEWARE[0], "whitenoise.middleware.WhiteNoiseMiddleware", *MIDDLEWARE[1:]]
STATIC_ROOT = None
WHITENOISE_ROOT = BASE_DIR / "web"
WHITENOISE_INDEX_FILE = True
WHITENOISE_ADD_HEADERS_FUNCTION = entetes
# Le dossier « v/<empreinte> » change à chaque version : le navigateur le garde sans rien redemander.
WHITENOISE_IMMUTABLE_FILE_TEST = r"^/v/"
WHITENOISE_MAX_AGE = 24 * 3600

CACHES = {"default": {"BACKEND": "django.core.cache.backends.db.DatabaseCache", "LOCATION": "cache"}}

# Sans ceci, Django n’écrit aucune erreur quand DEBUG est à False.
LOGGING = {
    "version": 1,
    "disable_existing_loggers": False,
    "formatters": {"date": {"format": "{asctime} {levelname} {message}", "style": "{"}},
    "handlers": {"erreurs": {"class": "logging.StreamHandler", "formatter": "date"}},
    "root": {"handlers": ["erreurs"], "level": "ERROR"},
}
