from django.urls import path

from .views import JournalView

urlpatterns = [path("audit", JournalView.as_view())]
