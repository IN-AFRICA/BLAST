from django.urls import path

from . import views

urlpatterns = [path("i/<uuid:reference>", views.image, name="image")]
