from django.db import models

from apps.contacts.models import Contact
from apps.portal.models import Document
from apps.segments.models import Segment
from apps.templates.models import Modele


class Etat(models.TextChoices):
    BROUILLON = "brouillon"
    PROGRAMMEE = "programmee"
    EN_COURS = "enCours"
    EN_PAUSE = "enPause"
    TERMINEE = "terminee"
    ANNULEE = "annulee"


class Campagne(models.Model):
    nom = models.CharField(max_length=150)
    modele = models.ForeignKey(Modele, models.SET_NULL, null=True, related_name="+")
    tous_contacts = models.BooleanField(default=False)
    segment = models.ForeignKey(Segment, models.SET_NULL, null=True, related_name="+")
    par_lot = models.PositiveIntegerField(default=500)
    pause_minutes = models.PositiveIntegerField(default=10)
    etat = models.CharField(max_length=12, choices=Etat.choices, default=Etat.BROUILLON, db_index=True)

    message = models.JSONField(null=True)
    regles = models.JSONField(null=True)
    segment_nom = models.CharField(max_length=150, blank=True)
    documents = models.ManyToManyField(Document, db_table="campaign_documents", related_name="campagnes")

    testee_le = models.DateTimeField(null=True)
    programmee_pour = models.DateTimeField(null=True)
    lancee_le = models.DateTimeField(null=True, db_index=True)
    terminee_le = models.DateTimeField(null=True)
    prochain_lot_le = models.DateTimeField(null=True)
    cree_le = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "campaigns"
        ordering = ["-id"]


class EtatEnvoi(models.TextChoices):
    EN_ATTENTE = "enAttente"
    EN_ENVOI = "enEnvoi"
    ENVOYE = "envoye"
    REBOND = "rebond"
    ECHEC = "echec"
    IGNORE = "ignore"
    ANNULE = "annule"


class Destinataire(models.Model):
    campagne = models.ForeignKey(Campagne, models.CASCADE, related_name="destinataires")
    contact = models.ForeignKey(Contact, models.SET_NULL, null=True, related_name="envois")
    email = models.EmailField()
    nom = models.CharField(max_length=310, blank=True)
    etat = models.CharField(max_length=10, choices=EtatEnvoi.choices, default=EtatEnvoi.EN_ATTENTE)
    essais = models.PositiveSmallIntegerField(default=0)
    traite_le = models.DateTimeField(null=True)
    ouvert_le = models.DateTimeField(null=True)
    clique_le = models.DateTimeField(null=True)
    desabonne_le = models.DateTimeField(null=True)
    plainte_le = models.DateTimeField(null=True)

    class Meta:
        db_table = "campaign_recipients"
        ordering = ["id"]
        constraints = [
            models.UniqueConstraint(fields=["campagne", "email"], name="un_envoi_par_adresse"),
            models.UniqueConstraint(fields=["campagne", "contact"], name="un_envoi_par_contact"),
        ]
        indexes = [models.Index(fields=["campagne", "etat", "id"], name="destinataire_file")]


class Lien(models.Model):
    campagne = models.ForeignKey(Campagne, models.CASCADE, related_name="liens")
    url = models.TextField()

    class Meta:
        db_table = "campaign_links"


class TypeEvenement(models.TextChoices):
    ENVOYE = "envoye"
    OUVERT = "ouvert"
    CLIQUE = "clique"
    REBOND = "rebond"
    PLAINTE = "plainte"
    DESABONNE = "desabonne"
    CONSULTE = "consulte"


class Evenement(models.Model):
    destinataire = models.ForeignKey(Destinataire, models.CASCADE, related_name="evenements")
    type = models.CharField(max_length=10, choices=TypeEvenement.choices)
    lien = models.ForeignKey(Lien, models.SET_NULL, null=True)
    document = models.ForeignKey(Document, models.SET_NULL, null=True, related_name="consultations")
    detail = models.CharField(max_length=500, blank=True)
    date = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "events"
        ordering = ["id"]
