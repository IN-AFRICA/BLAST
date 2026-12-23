from django.shortcuts import get_object_or_404
from drf_spectacular.utils import extend_schema
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.droits import Droit
from common.validation import valider

from .. import selectors, services
from ..models import Segment
from .serializers import AudienceSerializer, ReglesSerializer, SegmentSerializer


class SegmentsView(APIView):
    droit = Droit.GERER_CAMPAGNES

    @extend_schema(responses=SegmentSerializer(many=True))
    def get(self, request):
        return Response(SegmentSerializer(Segment.objects.all(), many=True).data)

    @extend_schema(request=SegmentSerializer, responses={201: SegmentSerializer})
    def post(self, request):
        segment = services.enregistrer(request.user, **valider(SegmentSerializer, request))
        return Response(SegmentSerializer(segment).data, status=201)


class SegmentView(APIView):
    droit = Droit.GERER_CAMPAGNES

    @extend_schema(responses=SegmentSerializer)
    def get(self, request, pk):
        return Response(SegmentSerializer(get_object_or_404(Segment, pk=pk)).data)

    @extend_schema(request=SegmentSerializer, responses=SegmentSerializer)
    def put(self, request, pk):
        segment = get_object_or_404(Segment, pk=pk)
        segment = services.enregistrer(request.user, **valider(SegmentSerializer, request), segment=segment)
        return Response(SegmentSerializer(segment).data)

    @extend_schema(responses={204: None})
    def delete(self, request, pk):
        services.supprimer(request.user, get_object_or_404(Segment, pk=pk))
        return Response(status=204)


class AudienceView(APIView):
    droit = Droit.GERER_CAMPAGNES

    @extend_schema(request=ReglesSerializer, responses=AudienceSerializer)
    def post(self, request):
        return Response(selectors.audience(valider(ReglesSerializer, request)["regles"]))
