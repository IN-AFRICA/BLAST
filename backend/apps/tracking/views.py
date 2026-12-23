import base64

from django.http import HttpResponse, HttpResponseNotFound, HttpResponseRedirect
from django.shortcuts import render
from django.views.decorators.cache import never_cache
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_GET, require_http_methods

from apps.campaigns.models import Destinataire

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


@require_http_methods(["GET", "POST"])
@csrf_exempt
def exemple(request):
    return render(request, "desabonnement/page.html", {"etat": "exemple"})
