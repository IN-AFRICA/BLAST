from datetime import datetime, timedelta
from enum import StrEnum

from django.db.models import Count, F, Min, Q, QuerySet, Value
from django.db.models.functions import Coalesce
from django.utils import timezone

from apps.contacts.selectors import confirmations_prevues
from apps.segments import selectors as segments
from apps.segments.regles import TOUS

from .models import Campagne, Destinataire, Etat, EtatEnvoi, Evenement

_PARTIS = Q(etat__in=[EtatEnvoi.ENVOYE, EtatEnvoi.REBOND])
_BILAN = {
    "destinataires": Count("pk"),
    "envoyes": Count("pk", filter=_PARTIS),
    "ignores": Count("pk", filter=Q(etat__in=[EtatEnvoi.IGNORE, EtatEnvoi.ECHEC])),
    "rebonds": Count("pk", filter=Q(etat=EtatEnvoi.REBOND)),
    "ouverts": Count("ouvert_le"),
    "cliques": Count("clique_le"),
    "desabonnes": Count("desabonne_le"),
    "plaintes": Count("plainte_le"),
}
BILAN_VIDE = dict.fromkeys(_BILAN, 0)


def regles_de(campagne: Campagne) -> dict | None:
    if campagne.regles is not None:
        return campagne.regles
    if campagne.tous_contacts:
        return TOUS
    return campagne.segment.regles if campagne.segment else None


def message_de(campagne: Campagne) -> dict | None:
    if campagne.message is not None:
        return campagne.message
    modele = campagne.modele
    if modele is None:
        return None
    return {"nom": modele.nom, "objet": modele.objet, "html": modele.html, "modifie_le": modele.modifie_le}


def audience_de(campagne: Campagne) -> dict[str, int] | None:
    regles = regles_de(campagne)
    if regles is None or campagne.etat not in (Etat.BROUILLON, Etat.PROGRAMMEE):
        return None
    return segments.audience(regles)


def bilans(campagnes) -> dict[int, dict[str, int]]:
    lignes = (
        Destinataire.objects.filter(campagne__in=campagnes).order_by().values("campagne_id").annotate(**_BILAN)
    )
    return {ligne.pop("campagne_id"): ligne for ligne in lignes}


def campagnes() -> QuerySet[Campagne]:
    return Campagne.objects.select_related("modele", "segment")


def prochaine_echeance() -> datetime | None:
    echeances = Campagne.objects.aggregate(
        depart=Min("programmee_pour", filter=Q(etat=Etat.PROGRAMMEE)),
        lot=Min("prochain_lot_le", filter=Q(etat=Etat.EN_COURS)),
    )
    echeances |= confirmations_prevues().aggregate(confirmation=Min("confirmation_prevue_le"))
    return min(filter(None, echeances.values()), default=None)


def destinataires(campagne: Campagne, etat: str = "") -> QuerySet[Destinataire]:
    requete = campagne.destinataires.all()
    if etat == EtatEnvoi.EN_ATTENTE:
        return requete.filter(etat__in=[EtatEnvoi.EN_ATTENTE, EtatEnvoi.EN_ENVOI])
    return requete.filter(etat=etat) if etat else requete


def _lancees(jours: int) -> QuerySet[Campagne]:
    return campagnes().filter(lancee_le__gte=timezone.now() - timedelta(days=jours))


def statistiques(jours: int) -> dict:
    lancees = list(_lancees(jours).order_by("-lancee_le"))
    par_campagne = bilans(lancees)
    total = {cle: sum(b[cle] for b in par_campagne.values()) for cle in BILAN_VIDE}
    return {"total": total, "campagnes": lancees, "bilans": par_campagne}


class Axe(StrEnum):
    PROVINCE = "province"
    PAYS = "pays"
    SECTEUR = "secteur"
    CATEGORIE = "categorie"
    SEGMENT = "segment"


def comparaison(jours: int, axe: Axe) -> list[dict]:
    champ = "campagne__segment_nom" if axe == Axe.SEGMENT else f"contact__{axe}"
    lignes = (
        Destinataire.objects.filter(campagne__in=_lancees(jours).values("pk"))
        .order_by()
        .values(valeur=Coalesce(F(champ), Value("")))
        .annotate(**_BILAN)
        .order_by("-envoyes", "valeur")
    )
    return [{"valeur": ligne.pop("valeur"), "bilan": ligne} for ligne in lignes]


def historique(contact_pk: int) -> QuerySet[Evenement]:
    evenements = Evenement.objects.filter(destinataire__contact=contact_pk)
    return evenements.select_related("destinataire__campagne", "lien").order_by("-date", "-id")


def bilan_contact(contact_pk: int) -> dict[str, int]:
    return Destinataire.objects.filter(contact=contact_pk).aggregate(**_BILAN)
