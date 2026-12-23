from datetime import date, timedelta

from django.conf import settings
from django.core.management.base import BaseCommand, CommandError
from django.db import transaction
from django.utils import timezone

from apps.accounts.droits import Role
from apps.accounts.models import Utilisateur
from apps.campaigns.models import Campagne, Destinataire, Etat, EtatEnvoi
from apps.contacts.models import Consentement, Contact, Statut, Suppression, Tag
from apps.segments.models import Segment
from apps.segments.regles import TOUS
from apps.templates.contenu import nettoyer
from apps.templates.models import Modele
from common.texte import simplifier

MOT_DE_PASSE = "blast-demo-2026"

COMPTES = [
    ("admin@blast.example", "Compte administrateur", Role.ADMINISTRATEUR),
    ("gestion@blast.example", "Compte gestionnaire", Role.GESTIONNAIRE),
    ("analyse@blast.example", "Compte analyste", Role.ANALYSTE),
]
PRENOMS = [
    "Aline", "Benoît", "Chantal", "David", "Esther", "Fabrice", "Grâce", "Hélène", "Isaac",
    "Joëlle", "Kevin", "Laetitia", "Moïse", "Nadine", "Olivier", "Patricia",
]  # fmt: skip
NOMS = [
    "Banza", "Ilunga", "Kabeya", "Kalala", "Kasongo", "Lukusa", "Mbuyi", "Mukendi", "Mutombo",
    "Ngoy", "Tshibanda", "Mwamba", "Kapinga",
]  # fmt: skip
ENTREPRISES = [
    ("Mines du Plateau", "minesduplateau", "Mines", "201 à 500"),
    ("Kivu Agro", "kivuagro", "Agriculture", "11 à 50"),
    ("Clinique des Palmiers", "palmiers", "Santé", "51 à 200"),
    ("Transports Lualaba", "translualaba", "Transport", "51 à 200"),
    ("École Horizon", "ecolehorizon", "Éducation", "11 à 50"),
    ("Solidarité Katanga", "solidaritekatanga", "ONG", "1 à 10"),
]
LIEUX = [
    ("Haut-Katanga", "Lubumbashi"),
    ("Lualaba", "Kolwezi"),
    ("Kinshasa", "Kinshasa"),
    ("Haut-Katanga", "Likasi"),
    ("Nord-Kivu", "Goma"),
]
POSTES = [
    "Direction générale", "Responsable des achats", "Communication", "Ressources humaines",
    "Informatique", "Comptabilité", "Logistique",
]  # fmt: skip
CATEGORIES = ["Client", "Prospect", "Partenaire"]
TAGS = ["Formation", "Événements", "Numérique", "Sécurité", "Emploi"]

INVITATION = """<h1>Bonjour {{prenom|à vous}},</h1>
<p>Nous ouvrons une nouvelle session de formation à {{ville|Lubumbashi}}.</p>
<ul>
  <li>Trois jours de pratique</li>
  <li>Un groupe de douze personnes</li>
</ul>
<p><a href="https://www.example.com/formation" style="display: inline-block; padding: 12px 24px; background-color: #004AAD; color: #FFFFFF; text-decoration: none">Voir le programme</a></p>
<p>À bientôt,<br>L’équipe IN AFRICA</p>"""
NOUVELLES = """<h1>Les nouvelles du mois</h1>
<p>Bonjour {{prenom|à vous}},</p>
<p>Voici ce qui a marqué le mois chez <strong>IN AFRICA</strong>.</p>
<h2>À la une</h2>
<p>Votre texte ici. <a href="https://www.example.com/actualites">Lire la suite</a></p>"""


class Command(BaseCommand):
    help = "Remplit une base de développement vide avec des données d’exemple."

    @transaction.atomic
    def handle(self, *args, **options):
        if not settings.DEBUG:
            raise CommandError("Réservé au développement.")
        if Contact.objects.exists() or Utilisateur.objects.filter(email=COMPTES[0][0]).exists():
            raise CommandError("La base contient déjà des données.")
        for email, nom, role in COMPTES:
            Utilisateur.objects.create_user(email, nom, role, MOT_DE_PASSE)
        contacts = [self.contact(i) for i in range(64)]
        mines, _ = self.segments()
        invitation = Modele.objects.create(
            nom="Invitation à une formation",
            objet="{{prenom|Bonjour}}, une formation pour {{entreprise|vous}}",
            html=nettoyer(INVITATION),
        )
        nouvelles = Modele.objects.create(
            nom="Nouvelles du mois", objet="Les nouvelles d’IN AFRICA", html=nettoyer(NOUVELLES)
        )
        self.campagne_terminee("Lettre d’information n°\u00a01", nouvelles, contacts, 78, derniere=False)
        self.campagne_terminee("Lettre d’information n°\u00a02", nouvelles, contacts, 20, derniere=True)
        Campagne.objects.create(
            nom="Lettre d’information n°\u00a03", modele=nouvelles, tous_contacts=True, par_lot=5, pause_minutes=1
        )
        Campagne.objects.create(nom="Formation pour les mines", modele=invitation, segment=mines)

        self.stdout.write(self.style.SUCCESS("Données d’exemple prêtes."))
        for email, _, role in COMPTES:
            self.stdout.write(f"  {email} ({role}), mot de passe : {MOT_DE_PASSE}")

    def contact(self, i: int) -> Contact:
        prenom, nom = PRENOMS[i % 16], NOMS[i % 13]
        entreprise, domaine, secteur, taille = ENTREPRISES[i % 6]
        province, ville = LIEUX[i % 5]
        statut = {5: Statut.DESABONNE, 9: Statut.REBOND}.get(i % 16, Statut.ACTIF)
        contact = Contact.objects.create(
            email=f"{simplifier(f'{prenom}.{nom}')}@{domaine}.example",
            prenom=prenom, nom=nom, entreprise=entreprise, poste=POSTES[i % 7], secteur=secteur,
            taille=taille, categorie=CATEGORIES[i % 3], pays="RD Congo", province=province,
            ville=ville, statut=statut,
        )  # fmt: skip
        noms = {TAGS[i % 5]} | ({TAGS[(i // 2 + 1) % 5]} if i % 2 == 0 else set())
        contact.tags.set([Tag.objects.get_or_create(nom=nom)[0] for nom in noms])
        if statut != Statut.ACTIF:
            Suppression.objects.create(email=contact.email, raison=statut)
        if i % 7 != 3:
            Consentement.objects.create(
                contact=contact,
                date=date(2026, 1 + i % 10, 1 + i % 28),
                canal=["Formulaire du site", "Salon", "Contrat"][i % 3],
                texte="J’accepte de recevoir les nouvelles d’IN AFRICA par e-mail.",
                source="Exemple",
                retrait=timezone.now() - timedelta(days=20) if statut == Statut.DESABONNE else None,
            )
        return contact

    def segments(self):
        return (
            Segment.objects.create(
                nom="Entreprises minières du Katanga",
                regles={
                    "liaison": "toutes",
                    "regles": [
                        {"champ": "secteur", "valeurs": ["Mines"]},
                        {"champ": "ville", "valeurs": ["Lubumbashi", "Kolwezi", "Likasi"]},
                    ],
                },
            ),
            Segment.objects.create(
                nom="Formation et emploi, sans les ONG",
                regles={
                    "liaison": "toutes",
                    "regles": [
                        {"champ": "tag", "valeurs": ["Formation", "Emploi"]},
                        {"liaison": "aucune", "regles": [{"champ": "secteur", "valeurs": ["ONG"]}]},
                    ],
                },
            ),
        )

    def campagne_terminee(self, nom, modele, contacts, il_y_a, derniere):
        lancee = timezone.now() - timedelta(days=il_y_a)
        campagne = Campagne.objects.create(
            nom=nom, modele=modele, tous_contacts=True, etat=Etat.TERMINEE, regles=TOUS,
            message={"nom": modele.nom, "objet": modele.objet, "html": modele.html},
            testee_le=lancee - timedelta(days=1), lancee_le=lancee,
            terminee_le=lancee + timedelta(minutes=1),
        )  # fmt: skip
        for contact in contacts:
            if not contact.consentements.exists():
                continue
            tirage = contact.pk * 7 + campagne.pk * 11
            rebond = derniere and contact.statut == Statut.REBOND
            Destinataire.objects.create(
                campagne=campagne, contact=contact, email=contact.email, nom=contact.nom_affiche,
                etat=EtatEnvoi.REBOND if rebond else EtatEnvoi.ENVOYE, traite_le=lancee,
                ouvert_le=lancee if not rebond and tirage % 10 < 4 else None,
                clique_le=lancee if not rebond and tirage % 10 < 2 else None,
                desabonne_le=lancee if derniere and contact.statut == Statut.DESABONNE else None,
            )  # fmt: skip
