from django.db.models import Exists, OuterRef, Prefetch, Q, QuerySet

from common.texte import simplifier

from .models import BaseLegale, Consentement, Contact, Statut, Suppression, Tag


def _consentement(**criteres) -> Exists:
    return Exists(Consentement.objects.filter(contact=OuterRef("pk"), actuel=True, **criteres))


def _accepte() -> Q:
    return Q(_consentement(retrait=None, base=BaseLegale.CONSENTEMENT))


def _sans_refus() -> Q:
    return Q(statut=Statut.ACTIF) & ~Q(Exists(Suppression.objects.filter(email=OuterRef("email"))))


def joignable() -> Q:
    confirme = Q(confirme_le__isnull=False) | ~Q(_consentement(base=BaseLegale.CONSENTEMENT))
    return _sans_refus() & Q(_consentement(retrait=None)) & confirme


def a_confirmer() -> Q:
    return _sans_refus() & _accepte() & Q(confirme_le=None)


def confirmations_prevues() -> QuerySet[Contact]:
    return Contact.objects.filter(a_confirmer(), confirmation_prevue_le__isnull=False)


def complets(contacts: QuerySet[Contact]) -> QuerySet[Contact]:
    return contacts.prefetch_related(
        "tags",
        Prefetch("consentements", Consentement.objects.filter(actuel=True), to_attr="actuels"),
    )


def _etat_consentement(etat: str) -> Q:
    return {
        "recu": _accepte() & Q(confirme_le__isnull=False),
        "aConfirmer": _accepte() & Q(confirme_le=None),
        "exception": Q(_consentement(retrait=None)) & ~Q(_consentement(base=BaseLegale.CONSENTEMENT)),
        "manquant": ~Q(_consentement()),
        "retire": Q(_consentement(retrait__isnull=False)),
    }.get(etat, Q())


def chercher(
    recherche: str = "",
    statut: str = "",
    consentement: str = "",
    secteur: str = "",
    ville: str = "",
    tag: str = "",
) -> QuerySet[Contact]:
    contacts = Contact.objects.all()
    for mot in simplifier(recherche).split():
        contacts = contacts.filter(recherche__contains=mot)
    if consentement:
        contacts = contacts.filter(_etat_consentement(consentement))
    if tag:
        contacts = contacts.filter(tags__nom=tag)
    egalites = {"statut": statut, "secteur": secteur, "ville": ville}
    return contacts.filter(**{champ: valeur for champ, valeur in egalites.items() if valeur})


def choix() -> dict[str, list[str]]:
    def valeurs(champ: str) -> list[str]:
        requete = Contact.objects.exclude(**{champ: ""}).order_by()
        return sorted(requete.values_list(champ, flat=True).distinct(), key=simplifier)

    return {
        "secteurs": valeurs("secteur"),
        "tailles": valeurs("taille"),
        "categories": valeurs("categorie"),
        "villes": valeurs("ville"),
        "provinces": valeurs("province"),
        "pays": valeurs("pays"),
        "tags": sorted(
            Tag.objects.filter(contacts__isnull=False).distinct().values_list("nom", flat=True),
            key=simplifier,
        ),
    }
