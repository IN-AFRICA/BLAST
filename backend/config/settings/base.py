import os
from datetime import timedelta
from email.utils import formataddr
from pathlib import Path

import environ

BASE_DIR = Path(__file__).resolve().parents[2]

env = environ.Env()
environ.Env.read_env(BASE_DIR / ".env")

DEBUG = False
ALLOWED_HOSTS = env.list("ALLOWED_HOSTS", default=[])

INSTALLED_APPS = [
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.staticfiles",
    "corsheaders",
    "rest_framework",
    "drf_spectacular",
    "apps.accounts",
    "apps.audit",
    "apps.contacts",
    "apps.segments",
    "apps.portal",
    "apps.templates",
    "apps.campaigns",
    "apps.delivery",
    "apps.tracking",
]

MIDDLEWARE = [
    "django.middleware.security.SecurityMiddleware",
    "corsheaders.middleware.CorsMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]

ROOT_URLCONF = "config.urls"
WSGI_APPLICATION = "config.wsgi.application"
APPEND_SLASH = False

TEMPLATES = [
    {
        "BACKEND": "django.template.backends.django.DjangoTemplates",
        "DIRS": [BASE_DIR / "gabarits"],
        "APP_DIRS": True,
    },
]

DATABASES = {"default": env.db("DATABASE_URL", default=f"sqlite:///{BASE_DIR / 'db.sqlite3'}")}
# Lus sans env() : un mot de passe peut contenir n’importe quel signe.
if mot_de_passe := os.environ.get("DATABASE_MOT_DE_PASSE"):
    DATABASES["default"]["PASSWORD"] = mot_de_passe
if DATABASES["default"]["ENGINE"] == "django.db.backends.sqlite3":
    DATABASES["default"]["OPTIONS"] = {
        "timeout": 20,
        "transaction_mode": "IMMEDIATE",
        "init_command": "PRAGMA journal_mode=WAL; PRAGMA synchronous=NORMAL;",
    }
elif DATABASES["default"]["ENGINE"] == "django.db.backends.mysql":
    # En octets : PyMySQL refuserait un mot de passe accentué.
    DATABASES["default"]["OPTIONS"] = {"charset": "utf8mb4", "password": DATABASES["default"]["PASSWORD"].encode()}
    DATABASES["default"]["TEST"] = {"CHARSET": "utf8mb4", "COLLATION": "utf8mb4_bin"}
DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"

LANGUAGE_CODE = "fr"
TIME_ZONE = "Africa/Lubumbashi"
USE_I18N = True
USE_TZ = True
STATIC_URL = "static/"
STATIC_ROOT = BASE_DIR / "staticfiles"

FICHIERS_ROOT = env("FICHIERS_ROOT", default="") or str(BASE_DIR / "fichiers")

AUTH_USER_MODEL = "accounts.Utilisateur"
PASSWORD_HASHERS = [
    "django.contrib.auth.hashers.Argon2PasswordHasher",
    "django.contrib.auth.hashers.PBKDF2PasswordHasher",
]
AUTH_PASSWORD_VALIDATORS = [
    {"NAME": f"django.contrib.auth.password_validation.{nom}", "OPTIONS": options}
    for nom, options in [
        ("UserAttributeSimilarityValidator", {"user_attributes": ("email", "nom")}),
        ("MinimumLengthValidator", {"min_length": 10}),
        ("CommonPasswordValidator", {}),
        ("NumericPasswordValidator", {}),
    ]
]
PASSWORD_RESET_TIMEOUT = 3 * 24 * 3600

DATA_UPLOAD_MAX_MEMORY_SIZE = 25 * 1024 * 1024

REST_FRAMEWORK = {
    "DEFAULT_AUTHENTICATION_CLASSES": ["apps.accounts.api.authentication.JetonAuthentication"],
    "DEFAULT_PERMISSION_CLASSES": ["apps.accounts.api.permissions.DroitRequis"],
    "DEFAULT_RENDERER_CLASSES": ["rest_framework.renderers.JSONRenderer"],
    "DEFAULT_PARSER_CLASSES": ["rest_framework.parsers.JSONParser"],
    "DEFAULT_SCHEMA_CLASS": "drf_spectacular.openapi.AutoSchema",
    "DEFAULT_THROTTLE_RATES": {"connexion": "30/min", "public": "120/min"},
    "EXCEPTION_HANDLER": "common.gestionnaire.gestionnaire",
    "NUM_PROXIES": env.int("NUM_PROXIES", default=0),
}
SPECTACULAR_SETTINGS = {
    "TITLE": "Blast",
    "VERSION": "2.0.0",
    "SERVE_INCLUDE_SCHEMA": False,
    "SERVE_AUTHENTICATION": [],
    "SERVE_PERMISSIONS": ["rest_framework.permissions.AllowAny"],
    "ENUM_NAME_OVERRIDES": {"StatutEnum": "apps.contacts.models.Statut"},
}

CORS_ALLOWED_ORIGINS = env.list("CORS_ALLOWED_ORIGINS", default=[])
CORS_ALLOW_CREDENTIALS = True
CORS_ALLOW_HEADERS = ["accept", "authorization", "content-type", "x-blast-client"]

DUREE_ACCES = timedelta(minutes=15)
DUREE_RENOUVELLEMENT = timedelta(days=14)
ESSAIS_MAX = 5
DUREE_BLOCAGE = timedelta(minutes=15)
COOKIE_RENOUVELLEMENT = "blast_session"
COOKIE_SECURISE = True

EMAIL_CONFIG = env.email("EMAIL_URL", default="consolemail://")
vars().update(EMAIL_CONFIG)
if mot_de_passe := os.environ.get("EMAIL_MOT_DE_PASSE"):
    EMAIL_HOST_PASSWORD = mot_de_passe
EMAIL_TIMEOUT = 20

URL_PUBLIQUE = env("URL_PUBLIQUE", default="http://localhost:8000").rstrip("/")
EXPEDITEUR_NOM = env("EXPEDITEUR_NOM", default="IN AFRICA")
EXPEDITEUR_EMAIL = env("EXPEDITEUR_EMAIL", default="notify@inkappi.com")
EXPEDITEUR_ADRESSE = env("EXPEDITEUR_ADRESSE", default="")
# Reçoit les réponses aux messages, et figure sur la page de confidentialité.
CONTACT_EMAIL = env("CONTACT_EMAIL", default="contact@inkappi.com")
EXIGER_DOMAINE_VERIFIE = env.bool("EXIGER_DOMAINE_VERIFIE", default=True)
DEFAULT_FROM_EMAIL = formataddr((EXPEDITEUR_NOM, EXPEDITEUR_EMAIL))
DOMAINE_RETOURS = env("DOMAINE_RETOURS", default="")
# Lit les avis de non-remise dans la boîte d’envoi, avec les accès de EMAIL_URL.
LIRE_RETOURS = env.bool("LIRE_RETOURS", default=False)
# Limite de l’hébergeur, pour tout le domaine. 0 : aucune.
ENVOIS_PAR_HEURE = env.int("ENVOIS_PAR_HEURE", default=40)
# Ce que l’enregistrement SPF du domaine doit autoriser.
SPF_AUTORISE = env("SPF_AUTORISE", default="include:spf.web-hosting.com")
DKIM_SELECTEUR = env("DKIM_SELECTEUR", default="default")
# Vide quand l’hébergeur gère la clé : il suffit alors qu’elle soit publiée.
DKIM_CLE_PUBLIQUE = env("DKIM_CLE_PUBLIQUE", default="")
