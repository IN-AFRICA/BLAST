import base64

from django.conf import settings
from django.http import HttpResponse, HttpResponseNotFound, HttpResponseRedirect
from django.shortcuts import render
from django.views.decorators.cache import never_cache
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_GET, require_http_methods

from apps.campaigns.models import Destinataire
from apps.contacts.models import Contact, Statut
from apps.contacts.selectors import a_confirmer, joignable
from apps.contacts.services import bloquer_adresse, confirmer

from . import jetons, services

_PIXEL = base64.b64decode("R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7")


@never_cache
@require_GET
def ouverture(request, jeton):
    if ids := jetons.lire("ouverture", jeton):
        services.noter_ouverture(ids[0])
    return HttpResponse(_PIXEL, content_type="image/gif")


@never_cache
@require_GET
def clic(request, jeton):
    ids = jetons.lire("clic", jeton)
    url = services.noter_clic(*ids) if ids else None
    return HttpResponseRedirect(url) if url else HttpResponseNotFound()


@never_cache
@csrf_exempt
@require_http_methods(["GET", "POST"])
def desabonnement(request, jeton):
    ids = jetons.lire("desabonnement", jeton)
    destinataire = Destinataire.objects.select_related("contact").filter(pk=ids[0]).first() if ids else None
    if destinataire is None:
        return render(request, "desabonnement/page.html", {"etat": "inconnu"}, status=404)
    # Un simple GET ne désabonne pas : les antivirus ouvrent les liens des messages.
    if request.method == "POST":
        services.desabonner(destinataire)
        return render(request, "desabonnement/page.html", {"etat": "fait"})
    return render(request, "desabonnement/page.html", {"etat": "question", "email": destinataire.email})


@never_cache
@csrf_exempt
@require_http_methods(["GET", "POST"])
def confirmation(request, jeton):
    contact = jetons.contact_de("confirmation", jeton)
    if contact is None:
        return render(request, "confirmation/page.html", {"etat": "inconnu"}, status=404)
    # Un simple GET ne confirme rien : les antivirus ouvrent les liens des messages.
    if request.method == "POST":
        confirmer(contact)
    lui = Contact.objects.filter(pk=contact.pk)
    if lui.filter(joignable()).exists():
        return render(request, "confirmation/page.html", {"etat": "fait"})
    if not lui.filter(a_confirmer()).exists():
        return render(request, "confirmation/page.html", {"etat": "inconnu"}, status=404)
    contexte = {"etat": "question", "email": contact.email, "nous": settings.EXPEDITEUR_NOM}
    return render(request, "confirmation/page.html", {**contexte, "refus": jetons.url_refus(contact)})


@never_cache
@csrf_exempt
@require_http_methods(["GET", "POST"])
def refus(request, jeton):
    contact = jetons.contact_de("refus", jeton)
    if contact is None:
        return render(request, "desabonnement/page.html", {"etat": "inconnu"}, status=404)
    if request.method == "POST":
        bloquer_adresse(contact.email, Statut.DESABONNE)
        return render(request, "desabonnement/page.html", {"etat": "fait"})
    return render(request, "desabonnement/page.html", {"etat": "question", "email": contact.email})


@require_http_methods(["GET", "POST"])
@csrf_exempt
def exemple(request):
    return render(request, "desabonnement/page.html", {"etat": "exemple"})
