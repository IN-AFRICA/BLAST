from django.urls import path

from . import views

urlpatterns = [
    path("contacts", views.ContactsView.as_view()),
    path("contacts/filters", views.ChoixView.as_view()),
    path("contacts/export", views.ExportView.as_view()),
    path("contacts/import", views.ImportView.as_view()),
    path("contacts/<int:pk>", views.ContactView.as_view()),
    path("contacts/<int:pk>/unsubscribe", views.DesabonnementView.as_view()),
    path("contacts/<int:pk>/confirmation", views.ConfirmationView.as_view()),
    path("suppressions", views.SuppressionsView.as_view()),
]
