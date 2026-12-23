from django.urls import path

from . import views

urlpatterns = [
    path("documents", views.DocumentsView.as_view()),
    path("documents/<int:pk>", views.DocumentView.as_view()),
    path("documents/<int:pk>/views", views.ConsultationsView.as_view()),
]
