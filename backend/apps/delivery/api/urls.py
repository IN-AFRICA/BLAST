from django.urls import path

from . import views

urlpatterns = [
    path("domains", views.DomainesView.as_view()),
    path("domains/<int:pk>", views.DomaineView.as_view()),
    path("domains/<int:pk>/verify", views.VerificationView.as_view()),
]
