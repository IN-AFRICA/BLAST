from django.db import models


class Domaine(models.Model):
    nom = models.CharField(max_length=253, unique=True)
    spf = models.BooleanField(default=False)
    dkim = models.BooleanField(default=False)
    dmarc = models.BooleanField(default=False)
    controle_le = models.DateTimeField(null=True)

    class Meta:
        db_table = "sending_domains"
        ordering = ["nom"]
