from django.conf import settings
from django.shortcuts import get_object_or_404
from drf_spectacular.utils import extend_schema
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.throttling import ScopedRateThrottle
from rest_framework.views import APIView

from common.erreurs import ErreurMetier
from common.validation import valider

from .. import services
from ..droits import Droit
from ..models import Utilisateur
from .serializers import (
    CodeConnexionSerializer,
    CodeSerializer,
    ConnexionSerializer,
    InvitationSerializer,
    ModificationSerializer,
    RenouvellementSerializer,
    SessionSerializer,
    UtilisateurSerializer,
)

CHEMIN_COOKIE = "/api/v1/auth/"


class AuthPublique(APIView):
    authentication_classes = []
    permission_classes = [AllowAny]
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = "connexion"

    def client(self, request) -> str:
        """L’en-tête oblige un navigateur à demander l’accord CORS avant d’envoyer le cookie."""
        client = request.headers.get("X-Blast-Client")
        if client not in ("web", "natif"):
            raise ErreurMetier("clientInconnu", 400)
        return client

    def repondre(self, request, jetons: services.Jetons) -> Response:
        corps = {
            "acces": jetons.acces,
            "utilisateur": UtilisateurSerializer(jetons.utilisateur).data,
        }
        if self.client(request) == "natif":
            return Response({**corps, "renouvellement": jetons.renouvellement})
        reponse = Response(corps)
        reponse.set_cookie(
            settings.COOKIE_RENOUVELLEMENT,
            jetons.renouvellement,
            max_age=settings.DUREE_RENOUVELLEMENT,
            path=CHEMIN_COOKIE,
            secure=settings.COOKIE_SECURISE,
            httponly=True,
            samesite="Strict",
        )
        return reponse


class ConnexionView(AuthPublique):
    @extend_schema(request=ConnexionSerializer, responses=SessionSerializer)
    def post(self, request):
        self.client(request)
        resultat = services.connecter(**valider(ConnexionSerializer, request))
        if isinstance(resultat, str):
            return Response({"jeton": resultat}, status=202)
        return self.repondre(request, resultat)


class CodeView(AuthPublique):
    @extend_schema(request=CodeConnexionSerializer, responses=SessionSerializer)
    def post(self, request):
        self.client(request)
        return self.repondre(request, services.verifier_code(**valider(CodeConnexionSerializer, request)))


class RenouvellementView(AuthPublique):
    @extend_schema(request=RenouvellementSerializer, responses=SessionSerializer)
    def post(self, request):
        if self.client(request) == "natif":
            jeton = valider(RenouvellementSerializer, request).get("renouvellement")
        else:
            jeton = request.COOKIES.get(settings.COOKIE_RENOUVELLEMENT)
        if not jeton:
            raise ErreurMetier("sessionExpiree", 401)
        return self.repondre(request, services.renouveler(jeton))


class DeconnexionView(APIView):
    droit = Droit.ETRE_CONNECTE

    @extend_schema(request=None, responses={204: None})
    def post(self, request):
        services.deconnecter(request.auth)
        reponse = Response(status=204)
        reponse.delete_cookie(settings.COOKIE_RENOUVELLEMENT, path=CHEMIN_COOKIE, samesite="Strict")
        return reponse


class DoubleAuthView(APIView):
    droit = Droit.ETRE_CONNECTE

    @extend_schema(request=None, responses={200: dict})
    def post(self, request):
        return Response({"cle": services.preparer_double_auth(request.user)})

    @extend_schema(request=CodeSerializer, responses={204: None})
    def put(self, request):
        services.activer_double_auth(request.user, valider(CodeSerializer, request)["code"])
        return Response(status=204)

    @extend_schema(responses={204: None})
    def delete(self, request):
        services.desactiver_double_auth(request.user)
        return Response(status=204)


class UtilisateursView(APIView):
    droit = Droit.ADMINISTRER

    @extend_schema(responses=UtilisateurSerializer(many=True))
    def get(self, request):
        return Response(UtilisateurSerializer(Utilisateur.objects.all(), many=True).data)

    @extend_schema(request=InvitationSerializer, responses={201: UtilisateurSerializer})
    def post(self, request):
        utilisateur = services.inviter(request.user, **valider(InvitationSerializer, request))
        return Response(UtilisateurSerializer(utilisateur).data, status=201)


class UtilisateurView(APIView):
    droit = Droit.ADMINISTRER

    @extend_schema(request=ModificationSerializer, responses=UtilisateurSerializer)
    def patch(self, request, pk):
        get_object_or_404(Utilisateur, pk=pk)
        utilisateur = services.modifier(request.user, pk, **valider(ModificationSerializer, request))
        return Response(UtilisateurSerializer(utilisateur).data)


class ReinitialisationView(APIView):
    droit = Droit.ADMINISTRER

    @extend_schema(request=None, responses={204: None})
    def post(self, request, pk):
        services.reinitialiser(request.user, get_object_or_404(Utilisateur, pk=pk, is_active=True))
        return Response(status=204)
