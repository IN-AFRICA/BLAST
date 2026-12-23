from django.shortcuts import get_object_or_404
from drf_spectacular.utils import extend_schema
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.droits import Droit
from common.validation import valider

from .. import services
from ..models import Domaine
from .serializers import DomaineSerializer


class DomainesView(APIView):
    droit = Droit.ADMINISTRER

    @extend_schema(responses=DomaineSerializer(many=True))
    def get(self, request):
        return Response(DomaineSerializer(Domaine.objects.all(), many=True).data)

    @extend_schema(request=DomaineSerializer, responses={201: DomaineSerializer})
    def post(self, request):
        domaine = services.ajouter_domaine(request.user, **valider(DomaineSerializer, request))
        return Response(DomaineSerializer(domaine).data, status=201)


class DomaineView(APIView):
    droit = Droit.ADMINISTRER

    @extend_schema(responses={204: None})
    def delete(self, request, pk):
        services.supprimer_domaine(request.user, get_object_or_404(Domaine, pk=pk))
        return Response(status=204)


class VerificationView(APIView):
    droit = Droit.ADMINISTRER

    @extend_schema(request=None, responses=DomaineSerializer)
    def post(self, request, pk):
        domaine = services.verifier_domaine(get_object_or_404(Domaine, pk=pk))
        return Response(DomaineSerializer(domaine).data)
