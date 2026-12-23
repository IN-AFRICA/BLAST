PAR_PAGE = 25


def paginer(requete, request, serializer):
    try:
        page = max(0, int(request.query_params.get("page", 0)))
    except ValueError:
        page = 0
    debut = page * PAR_PAGE
    return {
        "total": requete.count(),
        "resultats": serializer(requete[debut : debut + PAR_PAGE], many=True).data,
    }
