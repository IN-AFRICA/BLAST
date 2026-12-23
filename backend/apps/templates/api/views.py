from django.shortcuts import get_object_or_404
from drf_spectacular.utils import extend_schema
from rest_framework.parsers import MultiPartParser
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.droits import Droit
from common.validation import valider

from .. import images, services
from ..bibliotheque import bibliotheque
from ..blocs import rendre
from ..models import Modele
from .serializers import DepartSerializer, ImageSerializer, ModeleSerializer, RenduSerializer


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


class BibliothequeView(APIView):
    droit = Droit.GERER_CAMPAGNES

    @extend_schema(responses=DepartSerializer(many=True))
    def get(self, request):
        return Response(bibliotheque())


class RenduView(APIView):
    droit = Droit.GERER_CAMPAGNES

    @extend_schema(request=RenduSerializer, responses=RenduSerializer)
    def post(self, request):
        donnees = RenduSerializer(data=request.data, context={"apercu": True})
        donnees.is_valid(raise_exception=True)
        return Response({"html": rendre(donnees.validated_data["blocs"])})


class ImagesView(APIView):
    droit = Droit.GERER_CAMPAGNES
    parser_classes = [MultiPartParser]

    @extend_schema(request=ImageSerializer, responses={201: ImageSerializer})
    def post(self, request):
        return Response({"url": images.ajouter(valider(ImageSerializer, request)["fichier"])}, status=201)
