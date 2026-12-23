from django.urls import path

from .views import ChoisirMotDePasseView

urlpatterns = [
    path("compte/<uid>/<jeton>", ChoisirMotDePasseView.as_view(), name="choisir-mot-de-passe"),
]
