from rest_framework import serializers

from ..droits import Role
from ..models import Utilisateur


class UtilisateurSerializer(serializers.ModelSerializer):
    id = serializers.CharField()
    actif = serializers.BooleanField(source="is_active")
    double_auth = serializers.BooleanField(source="totp_actif")

    class Meta:
        model = Utilisateur
        fields = ["id", "email", "nom", "role", "actif", "double_auth"]


class ConnexionSerializer(serializers.Serializer):
    email = serializers.CharField(max_length=254)
    mot_de_passe = serializers.CharField(max_length=1000, trim_whitespace=False)


class CodeSerializer(serializers.Serializer):
    code = serializers.RegexField(r"^\d{6}$")


class CodeConnexionSerializer(CodeSerializer):
    jeton = serializers.CharField(max_length=500)


class RenouvellementSerializer(serializers.Serializer):
    renouvellement = serializers.CharField(max_length=200, required=False)


class SessionSerializer(serializers.Serializer):
    acces = serializers.CharField()
    renouvellement = serializers.CharField(required=False)
    utilisateur = UtilisateurSerializer()


class InvitationSerializer(serializers.Serializer):
    email = serializers.EmailField()
    nom = serializers.CharField(max_length=150)
    role = serializers.ChoiceField(Role.choices)


class ModificationSerializer(serializers.Serializer):
    role = serializers.ChoiceField(Role.choices)
    actif = serializers.BooleanField()
