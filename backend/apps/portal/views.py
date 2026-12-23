import uuid

from django.conf import settings
from django.http import HttpResponse, HttpResponseNotFound, HttpResponseRedirect
from django.shortcuts import render
from django.urls import reverse
from django.utils.decorators import method_decorator
from django.utils.http import content_disposition_header
from django.views import View
from django.views.decorators.cache import never_cache
from django.views.decorators.http import require_GET, require_POST

from common.texte import email_valide, normaliser_email

from . import liens, selectors, services

COOKIE = "blast_portail"


def _connecte(request) -> str | None:
    return liens.lire_session(request.COOKIES.get(COOKIE, ""))


def _masquer(email: str) -> str:
    nom, _, domaine = email.partition("@")
    return f"{nom[0]}•••@{domaine}"


@method_decorator(never_cache, name="dispatch")
class PortailView(View):
    def rendre(self, etat: str, status: int = 200, **contexte):
        contexte |= {"etat": etat, "emetteur": settings.EXPEDITEUR_NOM}
        reponse = render(self.request, "portail/page.html", contexte, status=status)
        reponse["Referrer-Policy"] = "same-origin"
        return reponse

    def get(self, request, reference=None):
        email = _connecte(request)
        if email is None:
            jeton = request.GET.get("p", "")
            connue = selectors.adresse_du_lien(jeton)
            return self.rendre("adresse", jeton=jeton, masque=_masquer(connue)) if connue else self.rendre("adresse")
        documents = selectors.documents_pour(email)
        if reference is None:
            return self.rendre("liste", documents=documents, email=email)
        document = documents.filter(reference=reference).first()
        if document is None:
            return self.rendre("refuse", 404, email=email, reference=reference)
        affichable = document.type in services.AFFICHABLES
        return self.rendre("document", document=document, email=email, affichable=affichable)

    def post(self, request, reference=None):
        if "code" in request.POST:
            return self._entrer(request)
        email = selectors.adresse_du_lien(request.POST.get("jeton", ""))
        email = email or normaliser_email(request.POST.get("email", ""))
        if not email_valide(email):
            return self.rendre("adresse", erreur=True)
        services.demander_code(email)
        return self.rendre("code", demande=liens.signer_demande(email))

    def _entrer(self, request):
        demande = request.POST.get("demande", "")
        email = liens.lire_demande(demande)
        if email is None:
            return self.rendre("adresse")
        if not services.verifier_code(email, "".join(request.POST["code"].split())):
            return self.rendre("code", demande=demande, erreur=True)
        reponse = HttpResponseRedirect(request.path)
        reponse.set_cookie(
            COOKIE,
            liens.signer_session(email),
            max_age=liens.DUREE_SESSION,
            path="/portail",
            secure=settings.COOKIE_SECURISE,
            httponly=True,
            samesite="Lax",
        )
        return reponse


@never_cache
@require_GET
def fichier(request, reference):
    email = _connecte(request)
    if email is None:
        return HttpResponseRedirect(reverse("portail-document", args=[reference]))
    document = selectors.documents_pour(email).filter(reference=reference).first()
    octets = services.consulter(email, document) if document else None
    if octets is None:
        return HttpResponseNotFound()
    joint = "telecharger" in request.GET or document.type not in services.AFFICHABLES
    return HttpResponse(
        octets,
        content_type=document.type,
        headers={"Content-Disposition": content_disposition_header(joint, document.fichier)},
    )


@require_POST
def sortir(request):
    try:
        suite = reverse("portail-document", args=[uuid.UUID(request.POST.get("reference", ""))])
    except ValueError:
        suite = reverse("portail")
    reponse = HttpResponseRedirect(suite)
    reponse.delete_cookie(COOKIE, path="/portail", samesite="Lax")
    return reponse
