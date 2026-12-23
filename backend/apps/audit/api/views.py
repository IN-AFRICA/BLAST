from drf_spectacular.utils import extend_schema
from rest_framework import serializers
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.droits import Droit
from common.pagination import paginer

from ..models import Entree


class EntreeSerializer(serializers.ModelSerializer):
    auteur = serializers.CharField(source="auteur_email")

    class Meta:
        model = Entree
        fields = ["date", "auteur", "action", "objet"]


class JournalView(APIView):
    droit = Droit.ADMINISTRER

    @extend_schema(responses=EntreeSerializer(many=True))
    def get(self, request):
        entrees = Entree.objects.all()
        if action := request.query_params.get("action"):
            entrees = entrees.filter(action=action)
        return Response(paginer(entrees, request, EntreeSerializer))
