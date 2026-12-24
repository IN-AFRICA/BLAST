from django.http import HttpResponse
from django.shortcuts import get_object_or_404
from drf_spectacular.utils import extend_schema
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.droits import Droit
from common.pagination import paginer
from common.validation import valider

from .. import selectors, services
from ..models import Contact, Suppression
from .serializers import ContactSerializer, ImportSerializer, SuppressionSerializer, apercu_import

FILTRES = ("recherche", "statut", "consentement", "secteur", "ville", "tag")


def _filtrer(request):
    return selectors.chercher(**{nom: request.query_params.get(nom, "") for nom in FILTRES})


def _repondre(contact, status=200):
    complet = selectors.complets(Contact.objects.filter(pk=contact.pk)).get()
    return Response(ContactSerializer(complet).data, status=status)


class ContactsView(APIView):
    droit = Droit.GERER_CONTACTS

    @extend_schema(responses=ContactSerializer(many=True))
    def get(self, request):
        return Response(paginer(selectors.complets(_filtrer(request)), request, ContactSerializer))

    @extend_schema(request=ContactSerializer, responses={201: ContactSerializer})
    def post(self, request):
        return _repondre(services.enregistrer(request.user, valider(ContactSerializer, request)), 201)


class ContactView(APIView):
    droit = Droit.GERER_CONTACTS

    @extend_schema(responses=ContactSerializer)
    def get(self, request, pk):
        return _repondre(get_object_or_404(Contact, pk=pk))

    @extend_schema(request=ContactSerializer, responses=ContactSerializer)
    def put(self, request, pk):
        contact = get_object_or_404(Contact, pk=pk)
        return _repondre(services.enregistrer(request.user, valider(ContactSerializer, request), contact))

    @extend_schema(responses={204: None})
    def delete(self, request, pk):
        services.supprimer(request.user, get_object_or_404(Contact, pk=pk))
        return Response(status=204)


class DesabonnementView(APIView):
    droit = Droit.GERER_CONTACTS

    @extend_schema(request=None, responses={204: None})
    def post(self, request, pk):
        services.desabonner(request.user, get_object_or_404(Contact, pk=pk))
        return Response(status=204)


class ConfirmationView(APIView):
    droit = Droit.GERER_CONTACTS

    @extend_schema(request=None, responses={204: None})
    def post(self, request, pk):
        services.demander_confirmation(request.user, get_object_or_404(Contact, pk=pk))
        return Response(status=204)

    @extend_schema(responses={204: None})
    def delete(self, request, pk):
        services.dispenser_de_confirmation(request.user, get_object_or_404(Contact, pk=pk))
        return Response(status=204)


class ChoixView(APIView):
    droit = Droit.GERER_CONTACTS

    @extend_schema(responses=dict)
    def get(self, request):
        return Response(selectors.choix())


class ExportView(APIView):
    droit = Droit.EXPORTER_CONTACTS

    @extend_schema(responses={(200, "text/csv"): bytes})
    def get(self, request):
        return HttpResponse(
            services.exporter(request.user, _filtrer(request)),
            content_type="text/csv; charset=utf-8",
            headers={"Content-Disposition": 'attachment; filename="contacts.csv"'},
        )


class ImportView(APIView):
    droit = Droit.GERER_CONTACTS

    @extend_schema(request=ImportSerializer, responses=dict)
    def post(self, request):
        rapport = services.importer(request.user, **valider(ImportSerializer, request))
        return Response({**rapport, "apercu": [apercu_import(e) for e in rapport["apercu"]]})


class SuppressionsView(APIView):
    droit = Droit.GERER_CONTACTS

    @extend_schema(responses=SuppressionSerializer(many=True))
    def get(self, request):
        return Response(paginer(Suppression.objects.all(), request, SuppressionSerializer))

    @extend_schema(request=SuppressionSerializer, responses={204: None})
    def post(self, request):
        services.bloquer(request.user, valider(SuppressionSerializer, request)["email"])
        return Response(status=204)
