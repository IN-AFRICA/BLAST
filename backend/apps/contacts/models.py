from django.db import models
from django.db.models import Q

from common.texte import simplifier


class Statut(models.TextChoices):
    ACTIF = "actif"
    DESABONNE = "desabonne"
    REBOND = "rebond"
    PLAINTE = "plainte"


class BaseLegale(models.TextChoices):
    CONSENTEMENT = "consentement"
    CLIENT_EXISTANT = "clientExistant"
    ADRESSE_IMPERSONNELLE = "adresseImpersonnelle"


class Tag(models.Model):
    nom = models.CharField(max_length=80, unique=True)

    class Meta:
        db_table = "tags"
        ordering = ["nom"]


class Contact(models.Model):
    email = models.EmailField(unique=True)
    prenom = models.CharField(max_length=150, blank=True)
    nom = models.CharField(max_length=150, blank=True)
    entreprise = models.CharField(max_length=200, blank=True)
    poste = models.CharField(max_length=200, blank=True)
    secteur = models.CharField(max_length=120, blank=True, db_index=True)
    taille = models.CharField(max_length=60, blank=True)
    categorie = models.CharField(max_length=120, blank=True)
    pays = models.CharField(max_length=120, blank=True)
    province = models.CharField(max_length=120, blank=True)
    ville = models.CharField(max_length=120, blank=True, db_index=True)
    statut = models.CharField(max_length=12, choices=Statut.choices, default=Statut.ACTIF, db_index=True)
    tags = models.ManyToManyField(Tag, db_table="contact_tags", related_name="contacts")
    cree_le = models.DateTimeField(auto_now_add=True)
    modifie_le = models.DateTimeField(auto_now=True)

    # Quand la personne a confirmé elle-même, depuis cette adresse.
    confirme_le = models.DateTimeField(null=True, blank=True)
    confirmation_prevue_le = models.DateTimeField(null=True, blank=True, db_index=True)
    confirmation_demandee_le = models.DateTimeField(null=True, blank=True, db_index=True)
    confirmation_essais = models.PositiveSmallIntegerField(default=0)

    recherche = models.TextField(editable=False)
    entreprise_simple = models.CharField(max_length=400, editable=False)
    poste_simple = models.CharField(max_length=400, editable=False)

    class Meta:
        db_table = "contacts"
        ordering = ["-id"]

    @property
    def nom_affiche(self) -> str:
        return f"{self.prenom} {self.nom}".strip() or self.email

    def preparer_recherche(self) -> None:
        self.recherche = simplifier(f"{self.prenom} {self.nom} {self.email} {self.entreprise}")
        self.entreprise_simple = simplifier(self.entreprise)
        self.poste_simple = simplifier(self.poste)

    def save(self, *args, **kwargs):
        self.preparer_recherche()
        super().save(*args, **kwargs)


class Consentement(models.Model):
    contact = models.ForeignKey(Contact, models.CASCADE, related_name="consentements")
    # Null pour une ancienne preuve : MySQL n’a pas de contrainte d’unicité partielle.
    actuel = models.BooleanField(null=True, default=True)
    base = models.CharField(max_length=24, choices=BaseLegale.choices, default=BaseLegale.CONSENTEMENT)
    date = models.DateField()
    canal = models.CharField(max_length=200, blank=True)
    texte = models.TextField()
    # Choix de l’équipe : la preuve suffit, aucun e-mail ne demande de confirmer.
    sans_confirmation = models.BooleanField(default=False)
    source = models.CharField(max_length=200, blank=True)
    retrait = models.DateTimeField(null=True, blank=True)
    cree_le = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "consents"
        constraints = [models.UniqueConstraint(fields=["contact", "actuel"], name="un_consentement_actuel")]


class Suppression(models.Model):
    email = models.EmailField(unique=True)
    raison = models.CharField(max_length=12, choices=Statut.choices)
    date = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "suppressions"
        ordering = ["-id"]
        constraints = [
            models.CheckConstraint(condition=~Q(raison=Statut.ACTIF), name="suppression_avec_raison")
        ]
