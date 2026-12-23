from django.urls import path

from . import views

urlpatterns = [
    path("u/exemple", views.exemple),
    path("u/<jeton>", views.desabonnement, name="desabonnement"),
    path("c/<jeton>", views.confirmation, name="confirmation"),
    path("r/<jeton>", views.refus, name="refus"),
    path("t/<jeton>", views.clic, name="clic"),
    path("o/<jeton>", views.ouverture, name="ouverture"),
]
