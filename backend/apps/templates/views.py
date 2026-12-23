from django.http import HttpResponse, HttpResponseNotFound
from django.views.decorators.http import require_GET

from . import images


@require_GET
def image(request, reference):
    trouvee = images.lire(reference)
    if trouvee is None:
        return HttpResponseNotFound()
    genre, octets = trouvee
    return HttpResponse(
        octets,
        content_type=genre,
        headers={
            "Cache-Control": "public, max-age=31536000, immutable",
            "Cross-Origin-Resource-Policy": "cross-origin",
            "Access-Control-Allow-Origin": "*",
        },
    )
