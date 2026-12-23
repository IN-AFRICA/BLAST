from django.contrib.auth.base_user import AbstractBaseUser, BaseUserManager
from django.db import models

from common.texte import normaliser_email

from .droits import DROITS, Droit, Role


class UtilisateurManager(BaseUserManager):
    def create_user(self, email, nom, role, password=None):
        utilisateur = self.model(email=normaliser_email(email), nom=nom, role=role)
        utilisateur.set_password(password)
        utilisateur.save()
        return utilisateur


class Utilisateur(AbstractBaseUser):
    email = models.EmailField(unique=True)
    nom = models.CharField(max_length=150)
    role = models.CharField(max_length=20, choices=Role.choices, default=Role.ANALYSTE)
    is_active = models.BooleanField(default=True)
    cree_le = models.DateTimeField(auto_now_add=True)

    totp_secret = models.CharField(max_length=255, blank=True)
    totp_actif = models.BooleanField(default=False)
    totp_dernier_pas = models.BigIntegerField(default=0)

    objects = UtilisateurManager()

    USERNAME_FIELD = "email"
    REQUIRED_FIELDS = ["nom"]

    class Meta:
        db_table = "users"
        ordering = ["id"]

    def peut(self, droit: Droit) -> bool:
        return droit in DROITS.get(self.role, ())


class Session(models.Model):
    utilisateur = models.ForeignKey(Utilisateur, models.CASCADE, related_name="sessions")
    acces = models.CharField(max_length=64, unique=True)
    acces_expire_le = models.DateTimeField()
    renouvellement = models.CharField(max_length=64, unique=True)
    renouvellement_expire_le = models.DateTimeField(db_index=True)
    cree_le = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "user_sessions"


class Essais(models.Model):
    email = models.EmailField(primary_key=True)
    echecs = models.PositiveSmallIntegerField(default=0)
    bloque_jusqua = models.DateTimeField(null=True)

    class Meta:
        db_table = "login_attempts"
