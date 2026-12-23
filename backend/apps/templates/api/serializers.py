from rest_framework import serializers

from ..contenu import variables_valides
from ..models import Modele


class ModeleSerializer(serializers.ModelSerializer):
    id = serializers.CharField(read_only=True)
    html = serializers.CharField(max_length=500_000, trim_whitespace=False)

    class Meta:
        model = Modele
        fields = ["id", "nom", "objet", "html", "modifie_le"]

    def _verifier(self, texte):
        if not variables_valides(texte):
            raise serializers.ValidationError("Variable inconnue ou accolades mal fermées.")
        return texte

    validate_objet = _verifier
    validate_html = _verifier
