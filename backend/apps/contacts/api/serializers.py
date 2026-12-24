from django.utils import timezone
from rest_framework import serializers

from ..models import BaseLegale, Consentement, Contact, Suppression

LIGNES_MAX = 20_000


class ConsentementSerializer(serializers.ModelSerializer):
    class Meta:
        model = Consentement
        fields = ["base", "date", "canal", "texte", "sans_confirmation", "retrait"]
        read_only_fields = ["retrait"]

    def validate_date(self, date):
        # Un jour de marge : l’appareil peut être dans un fuseau en avance.
        if (date - timezone.localdate()).days > 1:
            raise serializers.ValidationError("Date à venir.")
        return date

    def validate(self, donnees):
        donnees.setdefault("base", BaseLegale.CONSENTEMENT)
        donnees.setdefault("canal", "")
        if donnees["base"] == BaseLegale.CONSENTEMENT and not donnees["canal"]:
            raise serializers.ValidationError({"canal": "Obligatoire pour un consentement."})
        if donnees["base"] != BaseLegale.CONSENTEMENT and donnees.get("sans_confirmation"):
            raise serializers.ValidationError({"sans_confirmation": "Une exception se confirme toujours."})
        return donnees


class TagsField(serializers.ListField):
    child = serializers.CharField(max_length=80)

    def to_representation(self, valeur):
        return [tag.nom for tag in valeur.all()]


class ContactSerializer(serializers.ModelSerializer):
    id = serializers.CharField(read_only=True)
    email = serializers.EmailField()
    tags = TagsField(required=False, max_length=50)
    consentement = ConsentementSerializer(required=False, allow_null=True, write_only=True)

    class Meta:
        model = Contact
        fields = [
            "id", "email", "prenom", "nom", "entreprise", "poste", "secteur", "taille",
            "categorie", "pays", "province", "ville", "tags", "statut", "consentement",
            "confirme_le", "confirmation_prevue_le", "confirmation_demandee_le",
        ]  # fmt: skip
        read_only_fields = ["statut", "confirme_le", "confirmation_prevue_le", "confirmation_demandee_le"]

    def to_representation(self, contact):
        actuel = next(iter(contact.actuels), None)
        return {
            **super().to_representation(contact),
            "consentement": ConsentementSerializer(actuel).data if actuel else None,
        }


class LigneSerializer(serializers.Serializer):
    numero = serializers.IntegerField()
    email = serializers.CharField(allow_blank=True, max_length=1000)
    prenom = serializers.CharField(required=False, allow_blank=True)
    nom = serializers.CharField(required=False, allow_blank=True)
    entreprise = serializers.CharField(required=False, allow_blank=True)
    poste = serializers.CharField(required=False, allow_blank=True)
    secteur = serializers.CharField(required=False, allow_blank=True)
    taille = serializers.CharField(required=False, allow_blank=True)
    categorie = serializers.CharField(required=False, allow_blank=True)
    pays = serializers.CharField(required=False, allow_blank=True)
    province = serializers.CharField(required=False, allow_blank=True)
    ville = serializers.CharField(required=False, allow_blank=True)
    tags = serializers.ListField(child=serializers.CharField(), required=False)

    def validate(self, ligne):
        for champ, valeur in ligne.items():
            if champ == "tags":
                ligne[champ] = [tag[:80] for tag in valeur[:50]]
            elif champ not in ("numero", "email"):
                ligne[champ] = valeur[: Contact._meta.get_field(champ).max_length]
        return ligne


class ImportSerializer(serializers.Serializer):
    lignes = LigneSerializer(many=True, max_length=LIGNES_MAX)
    consentement = ConsentementSerializer(allow_null=True, default=None)
    simulation = serializers.BooleanField()


class SuppressionSerializer(serializers.ModelSerializer):
    email = serializers.EmailField()

    class Meta:
        model = Suppression
        fields = ["email", "raison"]
        read_only_fields = ["raison"]


def apercu_import(element: dict) -> dict:
    contact = element["contact"]
    champs = [c for c in ContactSerializer.Meta.fields if c not in ("id", "tags", "consentement")]
    consentement = element["consentement"]
    return {
        "id": "",
        **{champ: getattr(contact, champ) for champ in champs},
        "tags": element["tags"],
        "consentement": consentement and {**consentement, "retrait": None},
    }
