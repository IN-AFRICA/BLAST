from django.conf import settings
from django.db import models


class Action(models.TextChoices):
    CONNEXION = "connexion"
    CONTACT_ENREGISTRE = "contactEnregistre"
    CONTACT_SUPPRIME = "contactSupprime"
    CONTACT_DESABONNE = "contactDesabonne"
    CONFIRMATION_DEMANDEE = "confirmationDemandee"
    ADRESSE_BLOQUEE = "adresseBloquee"
    CONTACTS_IMPORTES = "contactsImportes"
    CONTACTS_EXPORTES = "contactsExportes"
    SEGMENT_ENREGISTRE = "segmentEnregistre"
    SEGMENT_SUPPRIME = "segmentSupprime"
    MODELE_ENREGISTRE = "modeleEnregistre"
    MODELE_SUPPRIME = "modeleSupprime"
    CAMPAGNE_ENREGISTREE = "campagneEnregistree"
    CAMPAGNE_SUPPRIMEE = "campagneSupprimee"
    CAMPAGNE_TESTEE = "campagneTestee"
    CAMPAGNE_LANCEE = "campagneLancee"
    CAMPAGNE_PROGRAMMEE = "campagneProgrammee"
    CAMPAGNE_SUSPENDUE = "campagneSuspendue"
    CAMPAGNE_REPRISE = "campagneReprise"
    CAMPAGNE_ANNULEE = "campagneAnnulee"
    UTILISATEUR_INVITE = "utilisateurInvite"
    UTILISATEUR_MODIFIE = "utilisateurModifie"
    DOCUMENT_AJOUTE = "documentAjoute"
    DOCUMENT_MODIFIE = "documentModifie"
    DOCUMENT_SUPPRIME = "documentSupprime"
    DOCUMENT_CONSULTE = "documentConsulte"
    DOMAINE_AJOUTE = "domaineAjoute"
    DOMAINE_SUPPRIME = "domaineSupprime"


class Entree(models.Model):
    date = models.DateTimeField(auto_now_add=True, db_index=True)
    auteur = models.ForeignKey(settings.AUTH_USER_MODEL, models.SET_NULL, null=True, related_name="+")
    auteur_email = models.EmailField()
    action = models.CharField(max_length=32, choices=Action.choices, db_index=True)
    objet = models.CharField(max_length=254, blank=True)

    class Meta:
        db_table = "audit_logs"
        ordering = ["-id"]

    def save(self, *args, **kwargs):
        if self.pk:
            raise TypeError("Le journal ne se modifie pas.")
        super().save(*args, **kwargs)

    def delete(self, *args, **kwargs):
        raise TypeError("Le journal ne s’efface pas.")
