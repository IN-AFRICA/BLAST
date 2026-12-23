from rest_framework import serializers

from ..blocs import BlocsField
from ..contenu import variables_valides
from ..models import Modele


class ModeleSerializer(serializers.ModelSerializer):
    id = serializers.CharField(read_only=True)
    html = serializers.CharField(max_length=500_000, trim_whitespace=False, required=False)
    blocs = BlocsField(allow_null=True, default=None)

    class Meta:
        model = Modele
        fields = ["id", "nom", "objet", "html", "blocs", "modifie_le"]

    def _verifier(self, texte):
        if not variables_valides(texte):
            raise serializers.ValidationError("Variable inconnue ou accolades mal fermées.")
        return texte

    validate_objet = _verifier
    validate_html = _verifier

    def validate(self, donnees):
        if donnees["blocs"] is None and "html" not in donnees:
            raise serializers.ValidationError({"html": "Ce champ est obligatoire."})
        return donnees


class RenduSerializer(serializers.Serializer):
    blocs = BlocsField(write_only=True)
    html = serializers.CharField(read_only=True)


class DepartSerializer(serializers.Serializer):
    cle = serializers.CharField()
    nom = serializers.CharField()
    objet = serializers.CharField()
    blocs = BlocsField()
    html = serializers.CharField()


class ImageSerializer(serializers.Serializer):
    fichier = serializers.FileField(write_only=True)
    url = serializers.CharField(read_only=True)
