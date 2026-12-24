import csv
import io
from collections.abc import Iterable
from datetime import timedelta

from django.db import IntegrityError, transaction
from django.db.models import Q, QuerySet
from django.utils import timezone

from apps.audit.models import Action
from apps.audit.services import noter
from common.erreurs import ErreurMetier
from common.texte import email_valide, normaliser_email

from .models import BaseLegale, Consentement, Contact, Statut, Suppression, Tag
from .selectors import a_confirmer

CHAMPS = (
    "prenom", "nom", "entreprise", "poste", "secteur", "taille",
    "categorie", "pays", "province", "ville",
)  # fmt: skip
DELAI_RAPPEL = timedelta(days=1)
_LOT = 500


def _raison(email: str) -> str | None:
    return Suppression.objects.filter(email=email).values_list("raison", flat=True).first()


def _tags(noms: Iterable[str]) -> list[Tag]:
    noms = {nom.strip() for nom in noms if nom.strip()}
    Tag.objects.bulk_create([Tag(nom=nom) for nom in noms], ignore_conflicts=True)
    return list(Tag.objects.filter(nom__in=noms))


def _changer_consentement(contact: Contact, nouveau: dict | None) -> None:
    actuel = contact.consentements.filter(actuel=True).first()
    if actuel and nouveau and all(getattr(actuel, champ) == valeur for champ, valeur in nouveau.items()):
        return
    if actuel:
        actuel.actuel = None
        actuel.save(update_fields=["actuel"])
    if nouveau:
        Consentement.objects.create(contact=contact, source="Saisie", **nouveau)


def enregistrer(auteur, donnees: dict, contact: Contact | None = None) -> Contact:
    email = normaliser_email(donnees["email"])
    try:
        with transaction.atomic():
            # Relu sous verrou : la personne peut confirmer ou se désabonner au même moment.
            verrouille = contact and Contact.objects.select_for_update().filter(pk=contact.pk).first()
            contact = verrouille or Contact()
            ancien_email = contact.email
            contact.email = email
            for champ in CHAMPS:
                setattr(contact, champ, donnees.get(champ, ""))
            if email != ancien_email:
                _suivre_adresse(contact)
            _suivre_confirmation(contact, donnees.get("consentement"))
            contact.save()
            contact.tags.set(_tags(donnees.get("tags", [])))
            _changer_consentement(contact, donnees.get("consentement"))
            noter(auteur, Action.CONTACT_ENREGISTRE, email)
    except IntegrityError:
        if Contact.objects.filter(email=email).exclude(pk=contact.pk).exists():
            raise ErreurMetier("adresseDejaUtilisee") from None
        raise
    return contact


def _suivre_adresse(contact: Contact) -> None:
    """Un rebond concerne l’adresse ; un refus suit la personne."""
    if contact.statut in (Statut.DESABONNE, Statut.PLAINTE):
        Suppression.objects.get_or_create(email=contact.email, defaults={"raison": contact.statut})
    else:
        contact.statut = _raison(contact.email) or Statut.ACTIF
    # Seule la nouvelle adresse peut confirmer pour elle-même.
    contact.confirme_le = contact.confirmation_demandee_le = contact.confirmation_prevue_le = None


def _suivre_confirmation(contact: Contact, consentement: dict | None) -> None:
    if consentement is None:
        contact.confirme_le = contact.confirmation_demandee_le = None
    inutile = consentement is None or consentement.get("sans_confirmation")
    if contact.confirme_le or contact.statut != Statut.ACTIF or inutile:
        contact.confirmation_prevue_le = None
    elif not contact.confirmation_prevue_le and not contact.confirmation_demandee_le:
        contact.confirmation_prevue_le = timezone.now()
        contact.confirmation_essais = 0


@transaction.atomic
def demander_confirmation(auteur, contact: Contact) -> None:
    maintenant = timezone.now()
    en_attente = Contact.objects.filter(a_confirmer(), pk=contact.pk, confirmation_prevue_le=None)
    recents = Q(confirmation_demandee_le__gt=maintenant - DELAI_RAPPEL)
    if not en_attente.exclude(recents).update(confirmation_prevue_le=maintenant, confirmation_essais=0):
        raise ErreurMetier("confirmationImpossible")
    noter(auteur, Action.CONFIRMATION_DEMANDEE, contact.email)


@transaction.atomic
def dispenser_de_confirmation(auteur, contact: Contact) -> None:
    preuve = Consentement.objects.filter(contact=contact, actuel=True, base=BaseLegale.CONSENTEMENT)
    en_attente = Contact.objects.filter(a_confirmer(), pk=contact.pk)
    if not en_attente.exists() or not preuve.update(sans_confirmation=True):
        raise ErreurMetier("confirmationImpossible")
    Contact.objects.filter(pk=contact.pk).update(confirmation_prevue_le=None)
    noter(auteur, Action.CONTACT_ENREGISTRE, contact.email)


def confirmer(contact: Contact) -> None:
    Contact.objects.filter(a_confirmer(), pk=contact.pk).update(
        confirme_le=timezone.now(), confirmation_prevue_le=None
    )


def supprimer(auteur, contact: Contact) -> None:
    with transaction.atomic():
        noter(auteur, Action.CONTACT_SUPPRIME, contact.email)
        contact.delete()


@transaction.atomic
def bloquer_adresse(email: str, raison: Statut) -> None:
    email = normaliser_email(email)
    Suppression.objects.get_or_create(email=email, defaults={"raison": raison})
    Contact.objects.filter(email=email, statut=Statut.ACTIF).update(statut=raison)
    if raison != Statut.REBOND:
        Consentement.objects.filter(contact__email=email, actuel=True, retrait=None).update(
            retrait=timezone.now()
        )


def desabonner(auteur, contact: Contact) -> None:
    with transaction.atomic():
        bloquer_adresse(contact.email, Statut.DESABONNE)
        noter(auteur, Action.CONTACT_DESABONNE, contact.email)


def bloquer(auteur, email: str) -> None:
    with transaction.atomic():
        bloquer_adresse(email, Statut.DESABONNE)
        noter(auteur, Action.ADRESSE_BLOQUEE, normaliser_email(email))


def _dans(modele, champ: str, emails: list[str], *valeurs: str):
    for debut in range(0, len(emails), _LOT):
        yield from modele.objects.filter(**{f"{champ}__in": emails[debut : debut + _LOT]}).values_list(*valeurs)


def importer(auteur, lignes: list[dict], consentement: dict | None, simulation: bool) -> dict:
    emails = [normaliser_email(ligne["email"]) for ligne in lignes]
    valides = [email for email in set(emails) if email_valide(email)]
    connus = {email for (email,) in _dans(Contact, "email", valides, "email")}
    raisons = dict(_dans(Suppression, "email", valides, "email", "raison"))

    maintenant = timezone.now()
    vus: set[str] = set()
    rejets, nouveaux, noms_tags = [], [], []
    for ligne, email in zip(lignes, emails, strict=True):
        if not email:
            raison = "emailManquant"
        elif not email_valide(email):
            raison = "emailInvalide"
        elif email in vus:
            raison = "doublon"
        elif email in connus:
            raison = "dejaPresent"
        else:
            raison = None
        vus.add(email)
        if raison:
            rejets.append({"numero": ligne["numero"], "email": email, "raison": raison})
            continue
        contact = Contact(
            email=email,
            statut=raisons.get(email, Statut.ACTIF),
            **{champ: ligne.get(champ, "") for champ in CHAMPS},
        )
        contact.preparer_recherche()
        if consentement and not consentement.get("sans_confirmation") and contact.statut == Statut.ACTIF:
            contact.confirmation_prevue_le = maintenant
        nouveaux.append(contact)
        noms_tags.append(ligne.get("tags", []))

    if not simulation:
        _ecrire(auteur, nouveaux, noms_tags, consentement)

    return {
        "nouveaux": len(nouveaux),
        "apercu": [
            {"contact": contact, "tags": tags, "consentement": consentement}
            for contact, tags in zip(nouveaux[:5], noms_tags[:5], strict=True)
        ],
        "rejets": rejets,
    }


@transaction.atomic
def _ecrire(auteur, contacts: list[Contact], noms_tags: list[list[str]], consentement: dict | None) -> None:
    try:
        with transaction.atomic():
            Contact.objects.bulk_create(contacts, batch_size=_LOT)
    except IntegrityError:
        raise ErreurMetier("importConcurrent") from None
    pks = dict(_dans(Contact, "email", [contact.email for contact in contacts], "email", "pk"))
    tags = {tag.nom: tag.pk for tag in _tags({nom for noms in noms_tags for nom in noms})}
    Contact.tags.through.objects.bulk_create(
        [
            Contact.tags.through(contact_id=pks[contact.email], tag_id=tags[nom])
            for contact, noms in zip(contacts, noms_tags, strict=True)
            for nom in {nom.strip() for nom in noms if nom.strip()}
        ],
        batch_size=_LOT,
    )
    if consentement:
        Consentement.objects.bulk_create(
            [Consentement(contact_id=pks[contact.email], source="Import", **consentement) for contact in contacts],
            batch_size=_LOT,
        )
    noter(auteur, Action.CONTACTS_IMPORTES, len(contacts))


def _neutraliser(valeur: str) -> str:
    return f"'{valeur}" if valeur.startswith(("=", "+", "-", "@", "\t", "\r")) else valeur


def exporter(auteur, contacts: QuerySet[Contact]) -> bytes:
    sortie = io.StringIO()
    csv_ = csv.writer(sortie, delimiter=";")
    csv_.writerow(
        ["E-mail", "Prénom", "Nom", "Entreprise", "Poste", "Secteur", "Effectif", "Catégorie",
         "Ville", "Province", "Pays", "Centres d’intérêt"]
    )  # fmt: skip
    nombre = 0
    for contact in contacts.prefetch_related("tags").iterator(chunk_size=1000):
        nombre += 1
        cellules = [
            contact.email, contact.prenom, contact.nom, contact.entreprise, contact.poste,
            contact.secteur, contact.taille, contact.categorie, contact.ville, contact.province,
            contact.pays, ", ".join(tag.nom for tag in contact.tags.all()),
        ]  # fmt: skip
        csv_.writerow([_neutraliser(cellule) for cellule in cellules])
    noter(auteur, Action.CONTACTS_EXPORTES, nombre)
    return b"\xef\xbb\xbf" + sortie.getvalue().encode()
