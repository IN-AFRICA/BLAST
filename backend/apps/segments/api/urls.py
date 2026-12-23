from django.urls import path

from . import views

urlpatterns = [
    path("segments", views.SegmentsView.as_view()),
    path("segments/preview", views.AudienceView.as_view()),
    path("segments/<int:pk>", views.SegmentView.as_view()),
]
