from datetime import timedelta
from smtplib import SMTPRecipientsRefused, SMTPServerDisconnected
from unittest.mock import patch
from urllib.parse import urlsplit

from django.core import mail
from django.core.management import call_command
from django.test import override_settings
from django.utils import timezone

from apps.audit.models import Entree
from apps.campaigns import services as campagnes
from apps.campaigns.models import Campagne
from apps.contacts.models import Contact, Suppression
from apps.contacts.selectors import joignable
from apps.delivery.confirmations import envoyer_demandes
from apps.delivery.models import Domaine
from apps.delivery.retours import traiter_message
from apps.templates.models import Modele
from common.essais import ApiTest

from .test_retours import AVIS

PREUVE = {"base": "consentement", "date": "2026-01-10", "canal": "Salon", "texte": "J’accepte"}
ENVOYER = "django.core.mail.EmailMultiAlternatives.send"


class ConfirmationsTest(ApiTest):
    def inscrire(self, email="aline@test.example", **champs) -> Contact:
        donnees = {"email": email, "prenom": "Aline", "consentement": PREUVE, **champs}
        return Contact.objects.get(pk=self.appeler("post", "contacts", donnees, 201)["id"])

    def liens(self, message) -> tuple[str, str]:
        confirmer = message.body.partition("Confirmer mon inscription (")[2].partition(")")[0]
        return urlsplit(confirmer).path, urlsplit(message.extra_headers["List-Unsubscribe"].strip("<>")).path

    def etat(self, etat: str) -> int:
        return self.appeler("get", f"contacts?consentement={etat}")["total"]

    def test_de_l_inscription_a_la_confirmation(self):
        contact = self.inscrire()
        self.assertFalse(Contact.objects.filter(joignable()).exists())
        call_command("moteur", duree=1)
        call_command("moteur", duree=1)
        message = mail.outbox.pop()
        self.assertEqual((mail.outbox, message.to), ([], ["aline@test.example"]))
        self.assertIn("Bonjour Aline,", message.body)
        self.assertIsNotNone(self.appeler("get", f"contacts/{contact.pk}")["confirmation_demandee_le"])

        page, _ = self.liens(message)
        self.assertContains(self.client.get(page), "aline@test.example")
        self.assertEqual(self.etat("aConfirmer"), 1)
        self.assertContains(self.client.post(page), "est confirmée")
        self.assertContains(self.client.get(page), "est confirmée")
        self.assertEqual((self.etat("aConfirmer"), self.etat("recu")), (0, 1))
        self.assertTrue(Contact.objects.filter(joignable()).exists())
        self.assertEqual(self.client.get(page[:-1]).status_code, 404)
        self.appeler("post", f"contacts/{contact.pk}/confirmation", statut=409)

    def test_modifier_la_fiche(self):
        contact = self.inscrire()
        envoyer_demandes()
        page, _ = self.liens(mail.outbox[0])
        donnees = {"email": contact.email, "ville": "Likasi", "consentement": PREUVE}
        self.appeler("put", f"contacts/{contact.pk}", donnees)
        envoyer_demandes()
        self.client.post(page)
        self.assertIsNotNone(self.appeler("put", f"contacts/{contact.pk}", donnees)["confirme_le"])
        self.assertEqual(len(mail.outbox), 1)

        lu = self.appeler("put", f"contacts/{contact.pk}", {**donnees, "email": "autre@test.example"})
        self.assertIsNone(lu["confirme_le"])
        self.assertEqual(self.client.post(page).status_code, 404)
        envoyer_demandes()
        self.assertEqual(mail.outbox[1].to, ["autre@test.example"])
        self.client.post(self.liens(mail.outbox[1])[0])
        self.assertEqual(self.etat("recu"), 1)

    def test_une_exception_se_confirme_aussi(self):
        for base in ("clientExistant", "adresseImpersonnelle"):
            self.inscrire(f"{base}@test.example", consentement={**PREUVE, "base": base, "canal": ""})
        self.assertFalse(Contact.objects.filter(joignable()).exists())
        self.assertEqual((self.etat("aConfirmer"), self.etat("exception")), (2, 0))
        envoyer_demandes()
        self.assertEqual({m.subject for m in mail.outbox}, {"Recevoir les messages d’IN AFRICA ?"})
        self.assertNotIn("accepté", mail.outbox[0].body)
        self.client.post(self.liens(mail.outbox[0])[0])
        self.assertEqual(Contact.objects.filter(joignable()).count(), 1)
        self.assertEqual((self.etat("aConfirmer"), self.etat("exception"), self.etat("recu")), (1, 1, 0))

    def test_l_equipe_peut_se_passer_de_confirmation(self):
        contact = self.inscrire(consentement={**PREUVE, "sans_confirmation": True})
        self.assertIsNone(contact.confirmation_prevue_le)
        self.assertTrue(Contact.objects.filter(joignable()).exists())
        self.assertEqual((self.etat("aConfirmer"), self.etat("recu")), (0, 1))
        # Une application plus ancienne n’envoie pas ce choix : il est gardé.
        self.appeler("put", f"contacts/{contact.pk}", {"email": contact.email, "consentement": PREUVE})
        self.assertTrue(self.appeler("get", f"contacts/{contact.pk}")["consentement"]["sans_confirmation"])
        self.appeler("post", f"contacts/{contact.pk}/confirmation", statut=409)
        self.appeler("delete", f"contacts/{contact.pk}/confirmation", statut=409)

        lignes = [{"numero": 1, "email": "b@test.example"}]
        preuve = {**PREUVE, "sans_confirmation": True}
        demande = {"lignes": lignes, "consentement": preuve, "simulation": False}
        self.assertTrue(self.appeler("post", "contacts/import", demande)["apercu"][0]["consentement"]["sans_confirmation"])
        envoyer_demandes()
        self.assertEqual(mail.outbox, [])
        self.assertEqual(Contact.objects.filter(joignable()).count(), 2)

        Suppression.objects.create(email="b@test.example", raison="desabonne")
        self.assertEqual(Contact.objects.filter(joignable(), email="b@test.example").count(), 0)

    def test_dispenser_un_contact_en_attente(self):
        contact = self.inscrire()
        self.appeler("delete", f"contacts/{contact.pk}/confirmation", statut=204)
        envoyer_demandes()
        self.assertEqual(mail.outbox, [])
        self.assertEqual(self.etat("recu"), 1)
        self.assertEqual(Entree.objects.latest("pk").action, "contactEnregistre")

    def test_une_exception_ne_se_dispense_pas(self):
        exception = {**PREUVE, "base": "clientExistant", "canal": ""}
        donnees = {"email": "x@test.example", "consentement": {**exception, "sans_confirmation": True}}
        self.appeler("post", "contacts", donnees, 400)
        contact = self.inscrire(consentement=exception)
        self.appeler("delete", f"contacts/{contact.pk}/confirmation", statut=409)
        self.assertFalse(Contact.objects.filter(joignable()).exists())

    def test_sans_preuve_rien_n_est_demande(self):
        self.inscrire("a@test.example", consentement=None)
        Suppression.objects.create(email="c@test.example", raison="desabonne")
        self.inscrire("c@test.example")
        envoyer_demandes()
        self.assertEqual(mail.outbox, [])
        self.assertEqual(self.etat("manquant"), 1)

    def test_refuser(self):
        contact = self.inscrire()
        envoyer_demandes()
        confirmer, refuser = self.liens(mail.outbox[0])
        self.assertContains(self.client.get(refuser), contact.email)
        self.assertEqual(Suppression.objects.count(), 0)
        self.client.post(refuser, {"List-Unsubscribe": "One-Click"})
        self.assertEqual(self.appeler("get", f"contacts/{contact.pk}")["statut"], "desabonne")
        self.assertEqual(self.client.post(confirmer).status_code, 404)
        self.assertEqual(self.client.post(confirmer.replace("/c/", "/r/")).status_code, 404)
        self.assertIsNone(Contact.objects.get().confirme_le)

    def test_redemander(self):
        chemin = f"contacts/{self.inscrire().pk}/confirmation"
        self.appeler("post", chemin, statut=409)
        envoyer_demandes()
        self.appeler("post", chemin, statut=409)
        Contact.objects.update(confirmation_demandee_le=timezone.now() - timedelta(hours=25))
        self.appeler("post", chemin, statut=204)
        self.assertEqual(Entree.objects.latest("pk").action, "confirmationDemandee")
        envoyer_demandes()
        self.assertEqual(len(mail.outbox), 2)

    @override_settings(ENVOIS_PAR_HEURE=4)
    def test_la_limite_est_partagee_avec_les_campagnes(self):
        for i in range(5):
            self.creer_contact(f"c{i}@test.example")
        modele = Modele.objects.create(nom="M", objet="Lettre", html="<p>x</p>")
        campagne = Campagne.objects.create(nom="E", modele=modele, tous_contacts=True, par_lot=5)
        campagnes.lancer(self.admin, campagne)
        for i in range(5):
            self.inscrire(f"n{i}@test.example")
        with patch("apps.campaigns.management.commands.moteur.time.sleep") as attendre:
            call_command("moteur", duree=30)
        self.assertEqual(attendre.call_count, 1)
        self.assertEqual([m.subject for m in mail.outbox], ["Confirmez votre inscription"] * 2 + ["Lettre"] * 2)

        Campagne.objects.update(etat="terminee")
        Contact.objects.exclude(confirmation_prevue_le=None).update(confirmation_prevue_le=timezone.now())
        envoyer_demandes()
        self.assertEqual(len(mail.outbox), 4)
        prevue = Contact.objects.exclude(confirmation_prevue_le=None).first().confirmation_prevue_le
        self.assertGreater(prevue - timezone.now(), timedelta(minutes=59))

    @override_settings(EXIGER_DOMAINE_VERIFIE=True)
    def test_rien_ne_part_d_un_domaine_non_verifie(self):
        self.inscrire()
        envoyer_demandes()
        self.assertEqual(mail.outbox, [])
        Domaine.objects.create(nom="inkappi.com", spf=True, dkim=True, dmarc=True)
        Contact.objects.update(confirmation_prevue_le=timezone.now())
        envoyer_demandes()
        self.assertEqual(len(mail.outbox), 1)

    def test_erreurs_du_serveur_mail(self):
        contact, suivant = self.inscrire(), self.inscrire("b@test.example")

        def essayer(erreur):
            Contact.objects.filter(pk=contact.pk).update(confirmation_prevue_le=timezone.now())
            with patch(ENVOYER, side_effect=erreur):
                envoyer_demandes()
            contact.refresh_from_db()
            return contact.confirmation_prevue_le and round((contact.confirmation_prevue_le - timezone.now()).seconds / 60)

        self.assertEqual(essayer(SMTPServerDisconnected("coupé")), 5)
        suivant.refresh_from_db()
        self.assertGreater(suivant.confirmation_prevue_le, timezone.now())
        plus_tard = SMTPRecipientsRefused({contact.email: (451, b"4.7.1 plus tard")})
        self.assertEqual([essayer(plus_tard) for _ in range(3)], [60, 60, None])
        self.assertIsNone(contact.confirmation_demandee_le)
        self.appeler("post", f"contacts/{contact.pk}/confirmation", statut=204)
        essayer(SMTPRecipientsRefused({contact.email: (550, b"5.1.1 inconnu")}))
        self.assertEqual(contact.statut, "rebond")

    def test_l_avis_de_non_remise_bloque_l_adresse(self):
        contact = self.inscrire()
        envoyer_demandes()
        entete = f"X-Blast-Envoi: {mail.outbox[0].extra_headers['X-Blast-Envoi']}"
        avis = AVIS.format(diagnostic="Diagnostic-Code: smtp; 550 5.1.1 inconnu", entete=entete).encode()
        self.assertEqual(traiter_message(avis.replace(b"Envoi: c", b"Envoi: c9")), "ignore")
        self.assertEqual(traiter_message(avis), "rebond")
        contact.refresh_from_db()
        self.assertEqual(contact.statut, "rebond")
