from django.urls import path

from . import views

urlpatterns = [
    path("auth/login", views.ConnexionView.as_view()),
    path("auth/code", views.CodeView.as_view()),
    path("auth/refresh", views.RenouvellementView.as_view()),
    path("auth/logout", views.DeconnexionView.as_view()),
    path("auth/2fa", views.DoubleAuthView.as_view()),
    path("users", views.UtilisateursView.as_view()),
    path("users/<int:pk>", views.UtilisateurView.as_view()),
    path("users/<int:pk>/reset", views.ReinitialisationView.as_view()),
]
