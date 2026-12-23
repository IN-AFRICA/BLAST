import re

from rest_framework import serializers

from .. import dns
from ..models import Domaine

_DOMAINE = re.compile(r"^(?=.{4,253}$)([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$")


class EnregistrementSerializer(serializers.Serializer):
    role = serializers.CharField()
    nom = serializers.CharField()
    valeur = serializers.CharField()
    verifie = serializers.BooleanField()


class DomaineSerializer(serializers.ModelSerializer):
    id = serializers.CharField(read_only=True)
    nom = serializers.CharField(max_length=253)
    dns = serializers.SerializerMethodField()

    class Meta:
        model = Domaine
        fields = ["id", "nom", "dns"]

    def validate_nom(self, nom):
        nom = nom.lower()
        if not _DOMAINE.match(nom):
            raise serializers.ValidationError("Domaine invalide.")
        return nom

    def get_dns(self, domaine) -> EnregistrementSerializer(many=True):
        return [
            {"role": cle.upper(), "nom": nom, "valeur": valeur, "verifie": getattr(domaine, cle)}
            for cle, (nom, valeur) in dns.attendus(domaine.nom).items()
        ]
