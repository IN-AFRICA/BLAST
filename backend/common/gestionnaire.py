from rest_framework.exceptions import APIException, ValidationError
from rest_framework.views import exception_handler


def gestionnaire(exc, context):
    reponse = exception_handler(exc, context)
    if reponse is None:
        return None
    if isinstance(exc, ValidationError):
        reponse.data = {"code": "invalide", "erreurs": exc.detail}
    elif isinstance(exc, APIException):
        reponse.data = {"code": exc.get_codes()}
    else:
        reponse.data = {"code": "introuvable" if reponse.status_code == 404 else "refuse"}
    return reponse
