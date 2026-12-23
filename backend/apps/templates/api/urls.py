from django.urls import path

from . import views

urlpatterns = [
    path("templates", views.ModelesView.as_view()),
    path("templates/library", views.BibliothequeView.as_view()),
    path("templates/render", views.RenduView.as_view()),
    path("templates/<int:pk>", views.ModeleView.as_view()),
    path("images", views.ImagesView.as_view()),
]
