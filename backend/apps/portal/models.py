import uuid

from django.db import models
from django.db.models import Q
from django.utils import timezone


class Document(models.Model):
    reference = models.UUIDField(default=uuid.uuid4, unique=True, editable=False)
    nom = models.CharField(max_length=150)
    fichier = models.CharField(max_length=255)
    type = models.CharField(max_length=100)
    taille = models.PositiveIntegerField()
    expire_le = models.DateTimeField(null=True)
    cree_le = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "documents"
        ordering = ["-id"]

    @staticmethod
    def ouverts() -> Q:
        return Q(expire_le=None) | Q(expire_le__gt=timezone.now())


class CodeAcces(models.Model):
    email = models.EmailField(db_index=True)
    empreinte = models.CharField(max_length=64)
    essais = models.PositiveSmallIntegerField(default=0)
    cree_le = models.DateTimeField(auto_now_add=True, db_index=True)

    class Meta:
        db_table = "portal_codes"
