from django.shortcuts import get_object_or_404
from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.droits import Droit
from apps.contacts.models import Contact
from common.erreurs import ErreurMetier
from common.pagination import paginer
from common.validation import valider

from .. import selectors, services
from ..models import Campagne
from .serializers import (
    CampagneEntreeSerializer,
    CampagneSerializer,
    ComparaisonSerializer,
    DestinataireSerializer,
    EvenementSerializer,
    LancementSerializer,
    StatistiquesSerializer,
    TestSerializer,
)


def _repondre(pk, status=200):
    campagne = get_object_or_404(selectors.campagnes(), pk=pk)
    contexte = {"bilans": selectors.bilans([campagne])}
    return Response(CampagneSerializer(campagne, context=contexte).data, status=status)


class CampagnesView(APIView):
    droit = Droit.GERER_CAMPAGNES

    @extend_schema(responses=CampagneSerializer(many=True))
    def get(self, request):
        campagnes = list(selectors.campagnes())
        contexte = {"bilans": selectors.bilans(campagnes)}
        return Response(CampagneSerializer(campagnes, many=True, context=contexte).data)

    @extend_schema(request=CampagneEntreeSerializer, responses={201: CampagneSerializer})
    def post(self, request):
        campagne = services.enregistrer(request.user, valider(CampagneEntreeSerializer, request))
        return _repondre(campagne.pk, 201)


class CampagneView(APIView):
    droit = Droit.GERER_CAMPAGNES

    @extend_schema(responses=CampagneSerializer)
    def get(self, request, pk):
        return _repondre(pk)

    @extend_schema(request=CampagneEntreeSerializer, responses=CampagneSerializer)
    def put(self, request, pk):
        campagne = get_object_or_404(Campagne, pk=pk)
        services.enregistrer(request.user, valider(CampagneEntreeSerializer, request), campagne)
        return _repondre(pk)

    @extend_schema(responses={204: None})
    def delete(self, request, pk):
        services.supprimer(request.user, get_object_or_404(Campagne, pk=pk))
        return Response(status=204)


class ActionView(APIView):
    droit = Droit.GERER_CAMPAGNES
    executer = None

    @extend_schema(request=None, responses=CampagneSerializer)
    def post(self, request, pk):
        type(self).executer(request.user, get_object_or_404(Campagne, pk=pk))
        return _repondre(pk)


class SuspensionView(ActionView):
    executer = staticmethod(services.suspendre)


class RepriseView(ActionView):
    executer = staticmethod(services.reprendre)


class AnnulationView(ActionView):
    executer = staticmethod(services.annuler)


class LancementView(APIView):
    droit = Droit.GERER_CAMPAGNES

    @extend_schema(request=LancementSerializer, responses=CampagneSerializer)
    def post(self, request, pk):
        campagne = get_object_or_404(Campagne, pk=pk)
        services.lancer(request.user, campagne, **valider(LancementSerializer, request))
        return _repondre(pk)


class TestView(APIView):
    droit = Droit.GERER_CAMPAGNES

    @extend_schema(request=TestSerializer, responses=CampagneSerializer)
    def post(self, request, pk):
        campagne = get_object_or_404(selectors.campagnes(), pk=pk)
        services.tester(request.user, campagne, valider(TestSerializer, request)["adresses"])
        return _repondre(pk)


class DestinatairesView(APIView):
    droit = Droit.GERER_CAMPAGNES

    @extend_schema(responses=DestinataireSerializer(many=True))
    def get(self, request, pk):
        campagne = get_object_or_404(Campagne, pk=pk)
        destinataires = selectors.destinataires(campagne, request.query_params.get("etat", ""))
        return Response(paginer(destinataires, request, DestinataireSerializer))


class HistoriqueView(APIView):
    droit = Droit.GERER_CONTACTS

    @extend_schema(responses=EvenementSerializer(many=True))
    def get(self, request, pk):
        get_object_or_404(Contact, pk=pk)
        page = paginer(selectors.historique(pk), request, EvenementSerializer)
        return Response({**page, "bilan": selectors.bilan_contact(pk)})


def _jours(request) -> int:
    try:
        return min(3650, max(1, int(request.query_params.get("jours", 30))))
    except ValueError:
        return 30


class StatistiquesView(APIView):
    droit = Droit.VOIR_STATISTIQUES

    @extend_schema(parameters=[OpenApiParameter("jours", int)], responses=StatistiquesSerializer)
    def get(self, request):
        statistiques = selectors.statistiques(_jours(request))
        return Response(StatistiquesSerializer(statistiques, context={"bilans": statistiques["bilans"]}).data)


class ComparaisonView(APIView):
    droit = Droit.VOIR_STATISTIQUES

    @extend_schema(
        parameters=[OpenApiParameter("jours", int), OpenApiParameter("axe", enum=list(selectors.Axe))],
        responses=ComparaisonSerializer(many=True),
    )
    def get(self, request):
        try:
            axe = selectors.Axe(request.query_params.get("axe", selectors.Axe.PROVINCE))
        except ValueError:
            raise ErreurMetier("axeInconnu", 400) from None
        return Response(ComparaisonSerializer(selectors.comparaison(_jours(request), axe), many=True).data)
