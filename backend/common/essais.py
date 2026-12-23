from datetime import date

from django.utils import timezone
from rest_framework.test import APITestCase

from apps.accounts.droits import Role
from apps.accounts.models import Utilisateur
from apps.accounts.services import _ouvrir
from apps.contacts.models import Consentement, Contact


class ApiTest(APITestCase):
    def setUp(self):
        self.admin = Utilisateur.objects.create_user("admin@test.example", "Admin", Role.ADMINISTRATEUR, "mdp-solide-1")
        self.connecter(self.admin)

    def connecter(self, utilisateur):
        self.client.credentials(HTTP_AUTHORIZATION=f"Bearer {_ouvrir(utilisateur).acces}")

    def creer_contact(self, email, consenti=True, **champs) -> Contact:
        contact = Contact.objects.create(email=email, **{"confirme_le": timezone.now(), **champs})
        if consenti:
            Consentement.objects.create(contact=contact, date=date(2026, 1, 1), canal="Salon", texte="Oui")
        return contact

    def appeler(self, methode, chemin, donnees=None, statut=200):
        reponse = getattr(self.client, methode)(f"/api/v1/{chemin}", donnees, format="json")
        self.assertEqual(reponse.status_code, statut, getattr(reponse, "data", None))
        return getattr(reponse, "data", None)
