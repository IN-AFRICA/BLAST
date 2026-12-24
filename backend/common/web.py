def entetes(headers, chemin, url) -> None:
    """L’application web ne s’affiche pas dans le cadre d’un autre site.

    La page d’accueil désigne la version en cours : le navigateur la revérifie
    à chaque visite, alors qu’il garde le reste.
    """
    headers["X-Frame-Options"] = "DENY"
    if chemin.endswith("index.html"):
        headers["Cache-Control"] = "no-cache"
