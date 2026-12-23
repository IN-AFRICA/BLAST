from django.shortcuts import get_object_or_404
from drf_spectacular.utils import extend_schema
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.droits import Droit
from common.validation import valider

from .. import services
from ..models import Modele
from .serializers import ModeleSerializer


class ModelesView(APIView):
    droit = Droit.GERER_CAMPAGNES

    @extend_schema(responses=ModeleSerializer(many=True))
    def get(self, request):
        return Response(ModeleSerializer(Modele.objects.all(), many=True).data)

    @extend_schema(request=ModeleSerializer, responses={201: ModeleSerializer})
    def post(self, request):
        modele = services.enregistrer(request.user, **valider(ModeleSerializer, request))
        return Response(ModeleSerializer(modele).data, status=201)


class ModeleView(APIView):
    droit = Droit.GERER_CAMPAGNES

    @extend_schema(responses=ModeleSerializer)
    def get(self, request, pk):
        return Response(ModeleSerializer(get_object_or_404(Modele, pk=pk)).data)

    @extend_schema(request=ModeleSerializer, responses=ModeleSerializer)
    def put(self, request, pk):
        modele = get_object_or_404(Modele, pk=pk)
        modele = services.enregistrer(request.user, **valider(ModeleSerializer, request), modele=modele)
        return Response(ModeleSerializer(modele).data)

    @extend_schema(responses={204: None})
    def delete(self, request, pk):
        services.supprimer(request.user, get_object_or_404(Modele, pk=pk))
        return Response(status=204)
