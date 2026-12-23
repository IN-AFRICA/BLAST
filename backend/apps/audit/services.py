from .models import Action, Entree


def noter(auteur, action: Action, objet: object = "") -> None:
    Entree.objects.create(auteur=auteur, auteur_email=auteur.email, action=action, objet=str(objet)[:254])
