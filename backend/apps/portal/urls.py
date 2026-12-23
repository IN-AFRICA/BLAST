from django.urls import path

from . import views

urlpatterns = [
    path("portail", views.PortailView.as_view(), name="portail"),
    path("portail/sortir", views.sortir, name="portail-sortir"),
    path("portail/d/<uuid:reference>", views.PortailView.as_view(), name="portail-document"),
    path("portail/d/<uuid:reference>/fichier", views.fichier, name="portail-fichier"),
]
