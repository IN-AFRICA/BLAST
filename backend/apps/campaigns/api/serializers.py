from django.conf import settings
from rest_framework import serializers

from apps.segments.api.serializers import AudienceSerializer
from apps.segments.models import Segment
from apps.templates.models import Modele

from .. import selectors
from ..models import Campagne, Destinataire, EtatEnvoi, Evenement


class CampagneEntreeSerializer(serializers.Serializer):
    nom = serializers.CharField(max_length=150)
    modele = serializers.PrimaryKeyRelatedField(queryset=Modele.objects.all())
    tous_contacts = serializers.BooleanField()
    segment = serializers.PrimaryKeyRelatedField(queryset=Segment.objects.all(), allow_null=True)
    par_lot = serializers.IntegerField(min_value=1, max_value=5000)
    pause_minutes = serializers.IntegerField(min_value=1, max_value=1440)

    def validate(self, donnees):
        if donnees["tous_contacts"] == (donnees["segment"] is not None):
            raise serializers.ValidationError("Choisissez un segment, ou tous les contacts.")
        return donnees


class BilanSerializer(serializers.Serializer):
    destinataires = serializers.IntegerField()
    envoyes = serializers.IntegerField()
    ignores = serializers.IntegerField()
    rebonds = serializers.IntegerField()
    ouverts = serializers.IntegerField()
    cliques = serializers.IntegerField()
    desabonnes = serializers.IntegerField()
    plaintes = serializers.IntegerField()


class MessageSerializer(serializers.Serializer):
    nom = serializers.CharField()
    objet = serializers.CharField()
    html = serializers.CharField()
    modifie_le = serializers.DateTimeField(required=False, allow_null=True)


class CampagneResumeSerializer(serializers.ModelSerializer):
    """Sans le message ni l’audience : visible aussi par les analystes."""

    id = serializers.CharField()
    bilan = serializers.SerializerMethodField()

    class Meta:
        model = Campagne
        fields = ["id", "nom", "etat", "lancee_le", "terminee_le", "bilan"]

    def get_bilan(self, campagne) -> BilanSerializer:
        return self.context["bilans"].get(campagne.pk, selectors.BILAN_VIDE)


class CampagneSerializer(CampagneResumeSerializer):
    modele_id = serializers.CharField()
    segment_id = serializers.CharField()
    segment_nom = serializers.SerializerMethodField()
    message = serializers.SerializerMethodField()
    audience = serializers.SerializerMethodField()
    par_heure = serializers.SerializerMethodField()

    class Meta(CampagneResumeSerializer.Meta):
        fields = [
            *CampagneResumeSerializer.Meta.fields, "modele_id", "tous_contacts", "segment_id",
            "segment_nom", "par_lot", "pause_minutes", "par_heure", "message", "audience", "testee_le",
            "programmee_pour",
        ]  # fmt: skip

    def get_par_heure(self, _) -> int:
        """Limite de l’hébergeur. 0 : aucune."""
        return settings.ENVOIS_PAR_HEURE

    def get_segment_nom(self, campagne) -> str | None:
        return campagne.segment_nom or (campagne.segment.nom if campagne.segment else None)

    def get_message(self, campagne) -> MessageSerializer:
        message = selectors.message_de(campagne)
        return message and MessageSerializer(message).data

    def get_audience(self, campagne) -> AudienceSerializer:
        return selectors.audience_de(campagne)


class DestinataireSerializer(serializers.ModelSerializer):
    contact_id = serializers.CharField()
    etat = serializers.SerializerMethodField()
    ouvert = serializers.SerializerMethodField()
    clique = serializers.SerializerMethodField()
    desabonne = serializers.SerializerMethodField()
    plainte = serializers.SerializerMethodField()

    class Meta:
        model = Destinataire
        fields = ["contact_id", "nom", "email", "etat", "ouvert", "clique", "desabonne", "plainte"]

    def get_etat(self, d) -> str:
        return EtatEnvoi.EN_ATTENTE if d.etat == EtatEnvoi.EN_ENVOI else d.etat

    def get_ouvert(self, d) -> bool:
        return d.ouvert_le is not None

    def get_clique(self, d) -> bool:
        return d.clique_le is not None

    def get_desabonne(self, d) -> bool:
        return d.desabonne_le is not None

    def get_plainte(self, d) -> bool:
        return d.plainte_le is not None


class TestSerializer(serializers.Serializer):
    adresses = serializers.ListField(child=serializers.EmailField(), min_length=1, max_length=5)


class LancementSerializer(serializers.Serializer):
    quand = serializers.DateTimeField(allow_null=True, default=None)


class StatistiquesSerializer(serializers.Serializer):
    total = BilanSerializer()
    campagnes = CampagneResumeSerializer(many=True)


class ComparaisonSerializer(serializers.Serializer):
    valeur = serializers.CharField()
    bilan = BilanSerializer()


class EvenementSerializer(serializers.ModelSerializer):
    campagne_id = serializers.CharField(source="destinataire.campagne_id")
    campagne = serializers.CharField(source="destinataire.campagne.nom")
    detail = serializers.SerializerMethodField()

    class Meta:
        model = Evenement
        fields = ["type", "date", "campagne_id", "campagne", "detail"]

    def get_detail(self, evenement) -> str:
        return evenement.lien.url if evenement.lien else evenement.detail
