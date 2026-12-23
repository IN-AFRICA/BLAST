from datetime import timedelta

from django.utils import timezone

from apps.accounts.droits import Role
from apps.accounts.models import Utilisateur
from apps.campaigns.models import Campagne, Destinataire, Etat, Evenement
from common.essais import ApiTest


class AnalysesTest(ApiTest):
    def setUp(self):
        super().setUp()
        maintenant = timezone.now()
        self.recente = self.campagne("Récente", maintenant - timedelta(days=2), "Mines")
        ancienne = self.campagne("Ancienne", maintenant - timedelta(days=60), "")
        self.contact = self.creer_contact("a@test.example", province="Lualaba", secteur="Mines")
        autre = self.creer_contact("b@test.example", province="Kinshasa", secteur="Mines")
        sans = self.creer_contact("c@test.example")
        self.envoi = self.destinataire(self.recente, self.contact, clique_le=maintenant)
        self.destinataire(self.recente, autre)
        self.destinataire(self.recente, sans, etat="rebond")
        self.destinataire(self.recente, None, email="efface@test.example")
        self.destinataire(ancienne, self.contact)

    def campagne(self, nom, lancee_le, segment):
        return Campagne.objects.create(nom=nom, etat=Etat.TERMINEE, lancee_le=lancee_le, segment_nom=segment)

    def destinataire(self, campagne, contact, etat="envoye", **champs):
        champs = {"email": contact.email if contact else "", **champs}
        return Destinataire.objects.create(campagne=campagne, contact=contact, etat=etat, **champs)

    def comparer(self, axe, jours=30):
        lignes = self.appeler("get", f"stats/breakdown?axe={axe}&jours={jours}")
        return {
            ligne["valeur"]: (ligne["bilan"]["envoyes"], ligne["bilan"]["cliques"], ligne["bilan"]["rebonds"])
            for ligne in lignes
        }

    def test_comparaison(self):
        self.assertEqual(self.comparer("province"), {"Lualaba": (1, 1, 0), "Kinshasa": (1, 0, 0), "": (2, 0, 1)})
        self.assertEqual(self.comparer("secteur"), {"Mines": (2, 1, 0), "": (2, 0, 1)})
        self.assertEqual(self.comparer("segment", 90), {"Mines": (4, 1, 1), "": (1, 0, 0)})
        self.appeler("get", "stats/breakdown?axe=email", statut=400)

    def test_historique_d_un_contact(self):
        Evenement.objects.create(destinataire=self.envoi, type="envoye")
        lien = self.recente.liens.create(url="https://e.example/a")
        Evenement.objects.create(destinataire=self.envoi, type="clique", lien=lien)
        histoire = self.appeler("get", f"contacts/{self.contact.pk}/history")
        self.assertEqual([e["type"] for e in histoire["resultats"]], ["clique", "envoye"])
        self.assertEqual(histoire["resultats"][0]["detail"], "https://e.example/a")
        self.assertEqual(histoire["resultats"][0]["campagne"], "Récente")
        self.assertEqual((histoire["bilan"]["envoyes"], histoire["bilan"]["cliques"]), (2, 1))
        self.appeler("get", "contacts/999/history", statut=404)

    def test_un_analyste_compare_mais_ne_voit_aucun_contact(self):
        self.connecter(Utilisateur.objects.create_user("vue@test.example", "Vue", Role.ANALYSTE, "x"))
        self.assertTrue(self.comparer("pays"))
        self.appeler("get", f"contacts/{self.contact.pk}/history", statut=403)
