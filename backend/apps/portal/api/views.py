from django.shortcuts import get_object_or_404
from drf_spectacular.utils import extend_schema
from rest_framework.parsers import MultiPartParser
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.droits import Droit
from common.pagination import paginer
from common.validation import valider

from .. import selectors, services
from ..models import Document
from .serializers import AjoutSerializer, ConsultationSerializer, DocumentSerializer, ModificationSerializer


def _repondre(pk, status=200):
    return Response(DocumentSerializer(get_object_or_404(selectors.documents(), pk=pk)).data, status=status)


class DocumentsView(APIView):
    droit = Droit.GERER_CAMPAGNES
    parser_classes = [MultiPartParser]

    @extend_schema(responses=DocumentSerializer(many=True))
    def get(self, request):
        return Response(DocumentSerializer(selectors.documents(), many=True).data)

    @extend_schema(request=AjoutSerializer, responses={201: DocumentSerializer})
    def post(self, request):
        return _repondre(services.ajouter(request.user, **valider(AjoutSerializer, request)).pk, 201)


class DocumentView(APIView):
    droit = Droit.GERER_CAMPAGNES

    @extend_schema(responses=DocumentSerializer)
    def get(self, request, pk):
        return _repondre(pk)

    @extend_schema(request=ModificationSerializer, responses=DocumentSerializer)
    def put(self, request, pk):
        document = get_object_or_404(Document, pk=pk)
        services.modifier(request.user, document, **valider(ModificationSerializer, request))
        return _repondre(pk)

    @extend_schema(responses={204: None})
    def delete(self, request, pk):
        services.supprimer(request.user, get_object_or_404(Document, pk=pk))
        return Response(status=204)


class ConsultationsView(APIView):
    droit = Droit.GERER_CAMPAGNES

    @extend_schema(responses=ConsultationSerializer(many=True))
    def get(self, request, pk):
        document = get_object_or_404(Document, pk=pk)
        return Response(paginer(selectors.consultations(document), request, ConsultationSerializer))
