from django.db.models import Count, IntegerField, OuterRef, QuerySet, Subquery
from django.db.models.functions import Coalesce

from apps.accounts.droits import Droit
from apps.accounts.models import Utilisateur
from apps.campaigns.models import Destinataire, EtatEnvoi, Evenement, TypeEvenement

from . import liens
from .models import Document

_RECUS = [EtatEnvoi.ENVOYE, EtatEnvoi.EN_ENVOI]


def _compter(requete, groupe: str, champ: str) -> Coalesce:
    nombre = requete.order_by().values(groupe).annotate(n=Count(champ, distinct=True)).values("n")
    return Coalesce(Subquery(nombre, output_field=IntegerField()), 0)


def documents() -> QuerySet[Document]:
    return Document.objects.annotate(
        lecteurs=_compter(
            Evenement.objects.filter(document=OuterRef("pk"), type=TypeEvenement.CONSULTE),
            "document",
            "destinataire__email",
        ),
        destinataires=_compter(
            Destinataire.objects.filter(campagne__documents=OuterRef("pk"), etat__in=_RECUS),
            "campagne__documents",
            "email",
        ),
    )


def consultations(document: Document) -> QuerySet[Evenement]:
    return document.consultations.select_related("destinataire").order_by("-id")


def membre(email: str) -> Utilisateur | None:
    utilisateur = Utilisateur.objects.filter(email=email, is_active=True).first()
    return utilisateur if utilisateur and utilisateur.peut(Droit.GERER_CAMPAGNES) else None


def documents_pour(email: str) -> QuerySet[Document]:
    ouverts = Document.objects.filter(Document.ouverts())
    if membre(email):
        return ouverts
    recus = Destinataire.objects.filter(email=email, etat__in=_RECUS).values("campagne")
    return ouverts.filter(campagnes__in=recus).distinct()


def envoi_de(email: str, document: Document) -> Destinataire | None:
    envois = Destinataire.objects.filter(email=email, campagne__documents=document, etat__in=_RECUS)
    return envois.order_by("-id").first()


def adresse_du_lien(jeton: str) -> str | None:
    pk = liens.lire_destinataire(jeton)
    return Destinataire.objects.filter(pk=pk).values_list("email", flat=True).first() if pk else None
