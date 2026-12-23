from django.conf import settings
from django.shortcuts import render
from django.views.decorators.http import require_GET


@require_GET
def confidentialite(request):
    contexte = {
        "emetteur": settings.EXPEDITEUR_NOM,
        "emetteur_adresse": settings.EXPEDITEUR_ADRESSE,
        "contact": settings.CONTACT_DONNEES,
    }
    return render(request, "confidentialite.html", contexte)
