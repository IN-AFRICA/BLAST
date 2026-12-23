from django.urls import path

from . import views

urlpatterns = [
    path("templates", views.ModelesView.as_view()),
    path("templates/<int:pk>", views.ModeleView.as_view()),
]
