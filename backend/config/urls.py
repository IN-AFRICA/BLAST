from django.conf import settings
from django.urls import include, path
from drf_spectacular.views import SpectacularAPIView, SpectacularSwaggerView

api = [
    path("", include("apps.accounts.api.urls")),
    path("", include("apps.audit.api.urls")),
    path("", include("apps.contacts.api.urls")),
    path("", include("apps.segments.api.urls")),
    path("", include("apps.templates.api.urls")),
    path("", include("apps.campaigns.api.urls")),
    path("", include("apps.delivery.api.urls")),
]

urlpatterns = [
    path("api/v1/", include(api)),
    path("", include("apps.accounts.urls")),
    path("", include("apps.tracking.urls")),
]

if settings.DEBUG:
    urlpatterns += [
        path("api/schema", SpectacularAPIView.as_view(), name="schema"),
        path("api/docs", SpectacularSwaggerView.as_view(url_name="schema")),
    ]
