from django.db import models


class Segment(models.Model):
    nom = models.CharField(max_length=150)
    regles = models.JSONField()
    cree_le = models.DateTimeField(auto_now_add=True)
    modifie_le = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "segments"
        ordering = ["-id"]
