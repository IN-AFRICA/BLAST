def entetes(headers, chemin, url) -> None:
    """L’application web ne s’affiche pas dans le cadre d’un autre site."""
    headers["X-Frame-Options"] = "DENY"
