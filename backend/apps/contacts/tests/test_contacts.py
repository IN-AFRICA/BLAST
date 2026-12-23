from django.db import IntegrityError, connection, transaction
from django.test.utils import CaptureQueriesContext

from apps.contacts.models import Consentement, Contact, Statut, Suppression
from common.essais import ApiTest

PREUVE = {"base": "consentement", "date": "2026-01-10", "canal": "Salon", "texte": "J’accepte"}


class ContactsTest(ApiTest):
    def test_creer_chercher_modifier(self):
        contact = self.appeler(
            "post",
            "contacts",
            {"email": "Helene@Mines.example", "prenom": "Hélène", "tags": ["Emploi"], "consentement": PREUVE},
            201,
        )
        self.assertEqual(contact["email"], "helene@mines.example")
        self.assertEqual(contact["consentement"]["canal"], "Salon")
        self.assertEqual(self.appeler("get", "contacts?recherche=HELENE mines")["total"], 1)
        self.assertEqual(self.appeler("get", "contacts?tag=Emploi&consentement=aConfirmer")["total"], 1)
        self.assertEqual(self.appeler("get", "contacts?consentement=recu")["total"], 0)
        self.assertEqual(self.appeler("get", "contacts?consentement=manquant")["total"], 0)

        contact["ville"] = "Likasi"
        self.appeler("put", f"contacts/{contact['id']}", contact)
        self.assertEqual(Consentement.objects.count(), 1)
        self.assertEqual(self.appeler("get", "contacts/filters")["villes"], ["Likasi"])

    def test_adresse_deja_utilisee(self):
        self.creer_contact("a@test.example")
        erreur = self.appeler("post", "contacts", {"email": "A@test.example"}, 409)
        self.assertEqual(erreur["code"], "adresseDejaUtilisee")

    def test_changer_de_preuve_garde_l_ancienne(self):
        contact = self.creer_contact("a@test.example")
        self.appeler("put", f"contacts/{contact.pk}", {"email": contact.email, "consentement": PREUVE})
        self.assertEqual(contact.consentements.count(), 2)
        self.assertEqual(contact.consentements.get(actuel=True).texte, "J’accepte")
        self.appeler("put", f"contacts/{contact.pk}", {"email": contact.email, "consentement": {**PREUVE, "canal": "Site"}})
        self.assertEqual(contact.consentements.filter(actuel=None).count(), 2)
        with self.assertRaises(IntegrityError), transaction.atomic():
            Consentement.objects.create(contact=contact, date="2026-01-01", texte="Double")

    def test_le_desabonnement_survit_a_la_suppression(self):
        contact = self.creer_contact("a@test.example")
        self.appeler("post", f"contacts/{contact.pk}/unsubscribe", statut=204)
        lu = self.appeler("get", f"contacts/{contact.pk}")
        self.assertEqual(lu["statut"], "desabonne")
        self.assertIsNotNone(lu["consentement"]["retrait"])
        self.appeler("delete", f"contacts/{contact.pk}", statut=204)
        nouveau = self.appeler("post", "contacts", {"email": contact.email, "consentement": PREUVE}, 201)
        self.assertEqual(nouveau["statut"], "desabonne")

    def test_changer_d_adresse(self):
        rebond = self.creer_contact("r@test.example", statut=Statut.REBOND)
        refus = self.creer_contact("d@test.example", statut=Statut.DESABONNE)
        lu = self.appeler("put", f"contacts/{rebond.pk}", {"email": "r2@test.example"})
        self.assertEqual(lu["statut"], "actif")
        lu = self.appeler("put", f"contacts/{refus.pk}", {"email": "d2@test.example"})
        self.assertEqual(lu["statut"], "desabonne")
        self.assertTrue(Suppression.objects.filter(email="d2@test.example").exists())

    def test_bloquer_une_adresse(self):
        self.appeler("post", "suppressions", {"email": "Stop@test.example"}, 204)
        self.assertEqual(
            self.appeler("get", "suppressions")["resultats"], [{"email": "stop@test.example", "raison": "desabonne"}]
        )

    def test_export_neutralise_les_formules(self):
        self.creer_contact("a@test.example", nom="=1+1", entreprise="A;B")
        texte = self.client.get("/api/v1/contacts/export").content.decode("utf-8-sig")
        self.assertIn("'=1+1", texte)
        self.assertIn('"A;B"', texte)


class ImportTest(ApiTest):
    LIGNES = [
        {"numero": 2, "email": "Neuf@test.example", "prenom": "Neuf", "tags": ["Emploi", "Emploi "]},
        {"numero": 3, "email": "neuf@test.example"},
        {"numero": 4, "email": "pas une adresse"},
        {"numero": 5, "email": ""},
        {"numero": 6, "email": "connu@test.example"},
        {"numero": 7, "email": "bloque@test.example", "nom": "x" * 500},
    ]

    def test_simulation_puis_import(self):
        self.creer_contact("connu@test.example")
        Suppression.objects.create(email="bloque@test.example", raison=Statut.PLAINTE)
        demande = {"lignes": self.LIGNES, "consentement": PREUVE, "simulation": True}
        rapport = self.appeler("post", "contacts/import", demande)
        self.assertEqual(rapport["nouveaux"], 2)
        self.assertEqual(
            [(r["numero"], r["raison"]) for r in rapport["rejets"]],
            [(3, "doublon"), (4, "emailInvalide"), (5, "emailManquant"), (6, "dejaPresent")],
        )
        self.assertEqual(Contact.objects.count(), 1)

        self.appeler("post", "contacts/import", {**demande, "simulation": False})
        self.assertEqual(Contact.objects.count(), 3)
        neuf = Contact.objects.get(email="neuf@test.example")
        self.assertEqual([tag.nom for tag in neuf.tags.all()], ["Emploi"])
        self.assertEqual(neuf.consentements.get().source, "Import")
        self.assertEqual(list(Contact.objects.exclude(confirmation_prevue_le=None)), [neuf])
        self.assertEqual(Contact.objects.get(email="bloque@test.example").statut, "plainte")

    def test_tags_proches_restent_distincts(self):
        lignes = [{"numero": 2, "email": "a@test.example", "tags": ["Événements", "evenements", "EVENEMENTS"]}]
        self.appeler("post", "contacts/import", {"lignes": lignes, "consentement": None, "simulation": False})
        self.assertEqual(Contact.objects.get().tags.count(), 3)

    def test_deux_mille_lignes(self):
        lignes = [{"numero": i, "email": f"c{i}@test.example", "tags": ["T"]} for i in range(2000)]
        with CaptureQueriesContext(connection) as requetes:
            self.appeler("post", "contacts/import", {"lignes": lignes, "consentement": PREUVE, "simulation": False})
        self.assertLess(len(requetes), 100)
        self.assertEqual(Contact.objects.count(), 2000)
