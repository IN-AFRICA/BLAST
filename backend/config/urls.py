from django.conf import settings
from django.urls import include, path
from drf_spectacular.views import SpectacularAPIView, SpectacularSwaggerView

from common.pages import confidentialite

api = [
    path("", include("apps.accounts.api.urls")),
    path("", include("apps.audit.api.urls")),
    path("", include("apps.contacts.api.urls")),
    path("", include("apps.segments.api.urls")),
    path("", include("apps.templates.api.urls")),
    path("", include("apps.portal.api.urls")),
    path("", include("apps.campaigns.api.urls")),
    path("", include("apps.delivery.api.urls")),
]

urlpatterns = [
    path("api/v1/", include(api)),
    path("confidentialite", confidentialite),
    path("", include("apps.accounts.urls")),
    path("", include("apps.tracking.urls")),
    path("", include("apps.templates.urls")),
    path("", include("apps.portal.urls")),
]

if settings.DEBUG:
    urlpatterns += [
        path("api/schema", SpectacularAPIView.as_view(), name="schema"),
        path("api/docs", SpectacularSwaggerView.as_view(url_name="schema")),
    ]
