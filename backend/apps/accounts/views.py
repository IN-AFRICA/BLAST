from django.contrib.auth.forms import SetPasswordForm
from django.contrib.auth.tokens import default_token_generator
from django.shortcuts import render
from django.utils.decorators import method_decorator
from django.utils.http import urlsafe_base64_decode
from django.views import View
from django.views.decorators.cache import never_cache

from .models import Utilisateur


@method_decorator(never_cache, name="dispatch")
class ChoisirMotDePasseView(View):
    page = "compte/mot_de_passe.html"

    def dispatch(self, request, uid, jeton):
        try:
            pk = int(urlsafe_base64_decode(uid))
        except (ValueError, UnicodeDecodeError):
            pk = None
        self.utilisateur = Utilisateur.objects.filter(pk=pk, is_active=True).first()
        if self.utilisateur is None or not default_token_generator.check_token(self.utilisateur, jeton):
            return self.rendre(expire=True, status=410)
        return super().dispatch(request)

    def rendre(self, status=200, **contexte):
        reponse = render(self.request, self.page, contexte, status=status)
        reponse["Referrer-Policy"] = "same-origin"
        return reponse

    def get(self, request):
        return self.rendre(form=SetPasswordForm(self.utilisateur))

    def post(self, request):
        form = SetPasswordForm(self.utilisateur, request.POST)
        if not form.is_valid():
            return self.rendre(form=form)
        form.save()
        self.utilisateur.sessions.all().delete()
        return self.rendre(termine=True)
