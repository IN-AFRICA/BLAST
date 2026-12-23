from django.utils import timezone
from drf_spectacular.extensions import OpenApiAuthenticationExtension
from rest_framework.authentication import BaseAuthentication, get_authorization_header
from rest_framework.exceptions import AuthenticationFailed

from ..models import Session
from ..services import empreinte


class JetonAuthentication(BaseAuthentication):
    def authenticate(self, request):
        parties = get_authorization_header(request).split()
        if len(parties) != 2 or parties[0].lower() != b"bearer":
            return None
        session = (
            Session.objects.select_related("utilisateur")
            .filter(
                acces=empreinte(parties[1].decode("latin-1")),
                acces_expire_le__gt=timezone.now(),
                utilisateur__is_active=True,
            )
            .first()
        )
        if session is None:
            raise AuthenticationFailed(code="jetonExpire")
        return session.utilisateur, session

    def authenticate_header(self, request):
        return "Bearer"


class JetonScheme(OpenApiAuthenticationExtension):
    target_class = JetonAuthentication
    name = "jeton"

    def get_security_definition(self, auto_schema):
        return {"type": "http", "scheme": "bearer"}
