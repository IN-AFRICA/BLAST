import uuid

from django.db import models


class Modele(models.Model):
    nom = models.CharField(max_length=150)
    objet = models.CharField(max_length=250)
    html = models.TextField()
    blocs = models.JSONField(null=True)
    modifie_le = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "templates"
        ordering = ["-modifie_le"]


class Image(models.Model):
    reference = models.UUIDField(default=uuid.uuid4, unique=True, editable=False)
    type = models.CharField(max_length=20)
    cree_le = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "images"
