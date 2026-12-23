from datetime import datetime, timedelta

from django.conf import settings
from django.db import transaction
from django.utils import timezone

from apps.audit.models import Action
from apps.audit.services import noter
from apps.contacts.models import Contact
from apps.contacts.selectors import joignable
from apps.delivery import expedition
from apps.delivery.services import expediteur_autorise, noter_rebond
from apps.portal.liens import references_dans
from apps.portal.models import Document
from apps.segments import selectors as segments
from common.erreurs import ErreurMetier

from . import selectors
from .models import Campagne, Destinataire, Etat, EtatEnvoi, Evenement, Lien, TypeEvenement

ESSAIS_MAX = 3
_BAIL = timedelta(minutes=30)
_ATTENTE_SERVEUR = timedelta(minutes=1)
_HEURE = timedelta(hours=1)


def _verrouiller(pk: int, *etats: Etat) -> Campagne:
    campagne = Campagne.objects.select_for_update().get(pk=pk)
    if campagne.etat not in etats:
        raise ErreurMetier("etatInvalide")
    return campagne


@transaction.atomic
def enregistrer(auteur, donnees: dict, campagne: Campagne | None = None) -> Campagne:
    if campagne:
        campagne = _verrouiller(campagne.pk, Etat.BROUILLON)
        if campagne.modele_id != donnees["modele"].pk:
            campagne.testee_le = None
    else:
        campagne = Campagne()
    for champ, valeur in donnees.items():
        setattr(campagne, champ, valeur)
    campagne.save()
    noter(auteur, Action.CAMPAGNE_ENREGISTREE, campagne.nom)
    return campagne


@transaction.atomic
def supprimer(auteur, campagne: Campagne) -> None:
    campagne = _verrouiller(campagne.pk, Etat.BROUILLON)
    noter(auteur, Action.CAMPAGNE_SUPPRIMEE, campagne.nom)
    campagne.delete()


def tester(auteur, campagne: Campagne, adresses: list[str]) -> None:
    message = selectors.message_de(campagne)
    if campagne.etat != Etat.BROUILLON or message is None:
        raise ErreurMetier("etatInvalide")
    try:
        expedition.envoyer_test(message, adresses)
    except (expedition.ServeurIndisponible, expedition.AdresseRefusee, expedition.EchecTemporaire):
        raise ErreurMetier("envoiImpossible", 502) from None
    Campagne.objects.filter(pk=campagne.pk).update(testee_le=timezone.now())
    noter(auteur, Action.CAMPAGNE_TESTEE, campagne.nom)


@transaction.atomic
def lancer(auteur, campagne: Campagne, quand: datetime | None = None) -> None:
    campagne = _verrouiller(campagne.pk, Etat.BROUILLON)
    message, regles = selectors.message_de(campagne), selectors.regles_de(campagne)
    if message is None or regles is None:
        raise ErreurMetier("campagneIncomplete")
    if quand and quand <= timezone.now():
        raise ErreurMetier("dateFuture")
    if not expediteur_autorise():
        raise ErreurMetier("domaineNonVerifie")
    if not segments.contacts(regles).filter(joignable()).exists():
        raise ErreurMetier("aucunContact")

    campagne.message = {cle: message[cle] for cle in ("nom", "objet", "html")}
    campagne.regles = regles
    campagne.segment_nom = campagne.segment.nom if campagne.segment else ""
    if quand:
        campagne.etat = Etat.PROGRAMMEE
        campagne.programmee_pour = quand
        campagne.save()
        noter(auteur, Action.CAMPAGNE_PROGRAMMEE, campagne.nom)
    else:
        _demarrer(campagne)
        noter(auteur, Action.CAMPAGNE_LANCEE, campagne.nom)


def _demarrer(campagne: Campagne) -> None:
    contacts = segments.contacts(campagne.regles).filter(joignable()).order_by("pk")
    lot = []
    for contact in contacts.only("pk", "email", "prenom", "nom").iterator(chunk_size=1000):
        lot.append(
            Destinataire(campagne=campagne, contact=contact, email=contact.email, nom=contact.nom_affiche)
        )
        if len(lot) == 1000:
            Destinataire.objects.bulk_create(lot)
            lot = []
    Destinataire.objects.bulk_create(lot)
    Lien.objects.bulk_create(
        [Lien(campagne=campagne, url=url) for url in expedition.liens_a_suivre(campagne.message["html"])]
    )
    campagne.documents.set(Document.objects.filter(reference__in=references_dans(campagne.message["html"])))
    campagne.etat = Etat.EN_COURS
    campagne.lancee_le = campagne.prochain_lot_le = timezone.now()
    campagne.programmee_pour = None
    campagne.save()


@transaction.atomic
def suspendre(auteur, campagne: Campagne) -> None:
    campagne = _verrouiller(campagne.pk, Etat.EN_COURS)
    campagne.etat = Etat.EN_PAUSE
    campagne.save(update_fields=["etat"])
    noter(auteur, Action.CAMPAGNE_SUSPENDUE, campagne.nom)


@transaction.atomic
def reprendre(auteur, campagne: Campagne) -> None:
    campagne = _verrouiller(campagne.pk, Etat.EN_PAUSE)
    campagne.etat = Etat.EN_COURS
    campagne.prochain_lot_le = timezone.now()
    campagne.save(update_fields=["etat", "prochain_lot_le"])
    noter(auteur, Action.CAMPAGNE_REPRISE, campagne.nom)


@transaction.atomic
def annuler(auteur, campagne: Campagne) -> None:
    campagne = _verrouiller(campagne.pk, Etat.PROGRAMMEE, Etat.EN_COURS, Etat.EN_PAUSE)
    if campagne.etat == Etat.PROGRAMMEE:
        campagne.etat = Etat.BROUILLON
        campagne.message = campagne.regles = campagne.programmee_pour = None
    else:
        campagne.destinataires.filter(etat=EtatEnvoi.EN_ATTENTE).update(etat=EtatEnvoi.ANNULE)
        campagne.etat = Etat.ANNULEE
        campagne.terminee_le = timezone.now()
    campagne.save()
    noter(auteur, Action.CAMPAGNE_ANNULEE, campagne.nom)


def demarrer_programmees() -> None:
    dues = Campagne.objects.filter(etat=Etat.PROGRAMMEE, programmee_pour__lte=timezone.now())
    for pk in dues.values_list("pk", flat=True):
        with transaction.atomic():
            campagne = Campagne.objects.select_for_update().get(pk=pk)
            if campagne.etat == Etat.PROGRAMMEE:
                _demarrer(campagne)


def campagnes_dues() -> list[int]:
    return list(
        Campagne.objects.filter(etat=Etat.EN_COURS, prochain_lot_le__lte=timezone.now()).values_list(
            "pk", flat=True
        )
    )


def _places() -> tuple[int | None, datetime | None]:
    """Messages encore permis dans l’heure, et quand la prochaine place se libère."""
    if not settings.ENVOIS_PAR_HEURE:
        return None, None
    partis = Destinataire.objects.filter(traite_le__gt=timezone.now() - _HEURE).exclude(
        etat__in=[EtatEnvoi.EN_ATTENTE, EtatEnvoi.IGNORE]
    )
    premier = partis.order_by("traite_le").values_list("traite_le", flat=True).first()
    return max(0, settings.ENVOIS_PAR_HEURE - partis.count()), premier and premier + _HEURE


def envoyer_lot(pk: int) -> None:
    maintenant = timezone.now()
    en_cours = Campagne.objects.filter(pk=pk, etat=Etat.EN_COURS)
    if not en_cours.filter(prochain_lot_le__lte=maintenant).update(prochain_lot_le=maintenant + _BAIL):
        return
    campagne = Campagne.objects.get(pk=pk)

    # Un envoi interrompu a pu partir : mieux vaut un échec qu’un doublon.
    campagne.destinataires.filter(etat=EtatEnvoi.EN_ENVOI, traite_le__lt=maintenant - _BAIL).update(
        etat=EtatEnvoi.ECHEC
    )

    places, liberation = _places()
    if places == 0:
        en_cours.update(prochain_lot_le=liberation)
        return
    lot = campagne.par_lot if places is None else min(campagne.par_lot, places)

    suite = timedelta(minutes=campagne.pause_minutes)
    file = campagne.destinataires.filter(etat=EtatEnvoi.EN_ATTENTE)
    try:
        with expedition.Tournee(campagne) as tournee:
            for destinataire_pk in list(file.values_list("pk", flat=True)[:lot]):
                if not en_cours.exists():
                    return
                _traiter(tournee, destinataire_pk)
    except expedition.ServeurIndisponible:
        suite = _ATTENTE_SERVEUR

    reste = campagne.destinataires.filter(etat__in=[EtatEnvoi.EN_ATTENTE, EtatEnvoi.EN_ENVOI]).exists()
    if reste:
        en_cours.update(prochain_lot_le=timezone.now() + suite)
    else:
        en_cours.update(etat=Etat.TERMINEE, terminee_le=timezone.now(), prochain_lot_le=None)


def _traiter(tournee: expedition.Tournee, pk: int) -> None:
    reserve = Destinataire.objects.filter(pk=pk, etat=EtatEnvoi.EN_ATTENTE).update(
        etat=EtatEnvoi.EN_ENVOI, traite_le=timezone.now()
    )
    if not reserve:
        return
    destinataire = Destinataire.objects.get(pk=pk)
    contact = Contact.objects.filter(joignable(), pk=destinataire.contact_id).first()
    if contact is None or contact.email != destinataire.email:
        return _clore(destinataire, EtatEnvoi.IGNORE)
    try:
        tournee.envoyer(destinataire, contact)
    except expedition.ServeurIndisponible:
        Destinataire.objects.filter(pk=pk).update(etat=EtatEnvoi.EN_ATTENTE)
        raise
    except expedition.AdresseRefusee as refus:
        noter_rebond(destinataire, str(refus))
    except expedition.EchecTemporaire:
        destinataire.essais += 1
        destinataire.save(update_fields=["essais"])
        _clore(destinataire, EtatEnvoi.ECHEC if destinataire.essais >= ESSAIS_MAX else EtatEnvoi.EN_ATTENTE)
    else:
        _clore(destinataire, EtatEnvoi.ENVOYE)
        Evenement.objects.create(destinataire=destinataire, type=TypeEvenement.ENVOYE)


def _clore(destinataire: Destinataire, etat: EtatEnvoi) -> None:
    Destinataire.objects.filter(pk=destinataire.pk, etat=EtatEnvoi.EN_ENVOI).update(
        etat=etat, traite_le=timezone.now()
    )
