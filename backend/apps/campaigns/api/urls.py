from django.urls import path

from . import views

urlpatterns = [
    path("campaigns", views.CampagnesView.as_view()),
    path("campaigns/<int:pk>", views.CampagneView.as_view()),
    path("campaigns/<int:pk>/test", views.TestView.as_view()),
    path("campaigns/<int:pk>/schedule", views.LancementView.as_view()),
    path("campaigns/<int:pk>/pause", views.SuspensionView.as_view()),
    path("campaigns/<int:pk>/resume", views.RepriseView.as_view()),
    path("campaigns/<int:pk>/cancel", views.AnnulationView.as_view()),
    path("campaigns/<int:pk>/recipients", views.DestinatairesView.as_view()),
    path("contacts/<int:pk>/history", views.HistoriqueView.as_view()),
    path("stats", views.StatistiquesView.as_view()),
    path("stats/breakdown", views.ComparaisonView.as_view()),
]
