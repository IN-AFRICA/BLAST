from rest_framework import serializers

from .. import selectors
from ..models import Segment
from ..regles import ReglesInvalides, verifier


class ReglesField(serializers.JSONField):
    def to_internal_value(self, donnees):
        regles = super().to_internal_value(donnees)
        try:
            verifier(regles)
        except ReglesInvalides as erreur:
            raise serializers.ValidationError(str(erreur)) from None
        return regles


class ReglesSerializer(serializers.Serializer):
    regles = ReglesField()


class AudienceSerializer(serializers.Serializer):
    total = serializers.IntegerField()
    joignables = serializers.IntegerField()


class SegmentSerializer(serializers.ModelSerializer):
    id = serializers.CharField(read_only=True)
    regles = ReglesField()
    audience = serializers.SerializerMethodField()

    class Meta:
        model = Segment
        fields = ["id", "nom", "regles", "audience"]

    def get_audience(self, segment) -> AudienceSerializer:
        return selectors.audience(segment.regles)
