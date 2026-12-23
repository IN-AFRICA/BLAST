from django.db import models


class Modele(models.Model):
    nom = models.CharField(max_length=150)
    objet = models.CharField(max_length=250)
    html = models.TextField()
    modifie_le = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "templates"
        ordering = ["-modifie_le"]
