import tempfile

from .dev import *  # noqa: F403

DATABASES = {"default": {**DATABASES["default"]}}  # noqa: F405
if DATABASES["default"]["ENGINE"] == "django.db.backends.sqlite3":
    DATABASES["default"] = {"ENGINE": "django.db.backends.sqlite3", "NAME": ":memory:"}
PASSWORD_HASHERS = ["django.contrib.auth.hashers.MD5PasswordHasher"]
FICHIERS_ROOT = tempfile.mkdtemp(prefix="blast-essais-")
EMAIL_BACKEND = "django.core.mail.backends.locmem.EmailBackend"
