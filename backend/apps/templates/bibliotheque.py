from .blocs import rendre


def _titre(texte, **options):
    return {"type": "titre", "texte": texte, "niveau": 1, "alignement": "gauche", **options}


def _texte(texte, **options):
    return {"type": "texte", "texte": texte, "alignement": "gauche", **options}


def _bouton(texte, **options):
    return {"type": "bouton", "texte": texte, "lien": "https://", "alignement": "gauche", **options}


def _duo(titre, texte, image_a_droite=False):
    return {
        "type": "duo", "image": "", "description": "", "titre": titre, "texte": texte,
        "image_a_droite": image_a_droite,
    }  # fmt: skip


_IMAGE = {
    "type": "image", "image": "", "description": "", "lien": "", "largeur": 100, "alignement": "centre",
}  # fmt: skip
_TRAIT = {"type": "separateur"}
_SIGNATURE = _texte("À bientôt,\nL’équipe IN AFRICA")

MODELES = [
    {
        "cle": "nouvelles",
        "nom": "Lettre d’information",
        "objet": "Les nouvelles d’IN AFRICA",
        "blocs": [
            _IMAGE,
            _titre("Les nouvelles du mois"),
            _texte("Bonjour {{prenom|à vous}},\n\nVoici ce qui a marqué le mois."),
            _TRAIT,
            _duo("Première nouvelle", "Deux ou trois phrases pour donner envie de lire la suite."),
            _duo("Deuxième nouvelle", "Deux ou trois phrases pour donner envie de lire la suite.", True),
            _bouton("Tout lire", alignement="centre"),
            _SIGNATURE,
        ],
    },
    {
        "cle": "invitation",
        "nom": "Invitation à un événement",
        "objet": "{{prenom|Bonjour}}, vous êtes invité",
        "blocs": [
            _IMAGE,
            _titre("Vous êtes invité", alignement="centre"),
            _texte(
                "Bonjour {{prenom|à vous}},\n\nNous serions heureux de vous accueillir à notre prochain événement."
            ),
            _texte("- **Date** : jeudi 14 janvier, 9 h\n- **Lieu** : Lubumbashi\n- **Entrée** : gratuite"),
            _bouton("Je participe", alignement="centre"),
            _SIGNATURE,
        ],
    },
    {
        "cle": "annonce",
        "nom": "Annonce",
        "objet": "Du nouveau chez IN AFRICA",
        "blocs": [
            _titre("Votre annonce en une phrase"),
            _texte("Bonjour {{prenom|à vous}},\n\nExpliquez ce qui change, et ce que cela apporte."),
            _bouton("En savoir plus"),
            _SIGNATURE,
        ],
    },
    {
        "cle": "offre",
        "nom": "Offre de service",
        "objet": "Une offre pour {{entreprise|votre entreprise}}",
        "blocs": [
            _titre("Une offre pour {{entreprise|vous}}"),
            _texte("Bonjour {{prenom|à vous}},\n\nPrésentez le besoin auquel votre offre répond."),
            _titre("Ce que vous obtenez", niveau=2),
            _texte("- Premier avantage\n- Deuxième avantage\n- Troisième avantage"),
            _bouton("Demander un devis"),
            _SIGNATURE,
        ],
    },
    {
        "cle": "confidentiel",
        "nom": "Document confidentiel",
        "objet": "Un document vous attend",
        "blocs": [
            _titre("Un document vous attend"),
            _texte(
                "Bonjour {{prenom|à vous}},\n\nPour votre sécurité, il n’est pas joint à ce message. "
                "Ouvrez-le avec le code qui vous sera envoyé."
            ),
            {"type": "document", "texte": "Ouvrir le document", "document": "", "alignement": "gauche"},
            _SIGNATURE,
        ],
    },
]


def bibliotheque() -> list[dict]:
    return [{**modele, "html": rendre(modele["blocs"])} for modele in MODELES]
