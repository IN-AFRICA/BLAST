from rest_framework import serializers

from apps.campaigns.models import Evenement

from .. import liens
from ..models import Document


class DocumentSerializer(serializers.ModelSerializer):
    id = serializers.CharField()
    url = serializers.SerializerMethodField()
    lecteurs = serializers.IntegerField()
    destinataires = serializers.IntegerField()

    class Meta:
        model = Document
        fields = [
            "id", "reference", "nom", "fichier", "taille", "expire_le", "cree_le", "url", "lecteurs",
            "destinataires",
        ]  # fmt: skip

    def get_url(self, document) -> str:
        return liens.url_document(document.reference)


class ModificationSerializer(serializers.Serializer):
    nom = serializers.CharField(max_length=150)
    expire_le = serializers.DateTimeField(allow_null=True, default=None)


class AjoutSerializer(ModificationSerializer):
    fichier = serializers.FileField()


class ConsultationSerializer(serializers.ModelSerializer):
    contact_id = serializers.CharField(source="destinataire.contact_id", allow_null=True)
    nom = serializers.CharField(source="destinataire.nom")
    email = serializers.CharField(source="destinataire.email")

    class Meta:
        model = Evenement
        fields = ["contact_id", "nom", "email", "date"]
