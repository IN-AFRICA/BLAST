import re
from datetime import timedelta
from smtplib import SMTPRecipientsRefused, SMTPServerDisconnected
from unittest.mock import patch

from django.core import mail
from django.core.management import call_command
from django.db import IntegrityError, transaction
from django.test import override_settings
from django.utils import timezone

from apps.campaigns import services
from apps.campaigns.models import Campagne, Destinataire, Evenement
from apps.contacts.models import Contact, Suppression
from apps.contacts.services import desabonner
from apps.delivery.models import Domaine
from apps.delivery.retours import traiter
from apps.templates.models import Modele
from apps.tracking import jetons
from common.essais import ApiTest


class CampagnePrete(ApiTest):
    def setUp(self):
        super().setUp()
        self.contacts = [self.creer_contact(f"c{i}@test.example", prenom=f"P{i}") for i in range(5)]
        self.creer_contact("sans@test.example", consenti=False)
        self.modele = Modele.objects.create(
            nom="M",
            objet="Bonjour {{prenom}}",
            html='<p>{{prenom}} <a href="https://e.example/?a=1&amp;b=2">lien</a></p>',
        )
        donnees = {
            "nom": "Essai", "modele": self.modele.pk, "tous_contacts": True, "segment": None,
            "par_lot": 2, "pause_minutes": 1,
        }  # fmt: skip
        self.pk = self.appeler("post", "campaigns", donnees, 201)["id"]

    def lancer(self, **donnees):
        return self.appeler("post", f"campaigns/{self.pk}/schedule", donnees)

    def lot(self):
        Campagne.objects.filter(prochain_lot_le__isnull=False).update(prochain_lot_le=timezone.now())
        services.envoyer_lot(int(self.pk))
        return self.appeler("get", f"campaigns/{self.pk}")


class CampagnesTest(CampagnePrete):
    def test_parcours_par_lots(self):
        self.assertEqual(self.appeler("get", f"campaigns/{self.pk}")["audience"], {"total": 6, "joignables": 5})
        lancee = self.lancer()
        self.assertEqual((lancee["etat"], lancee["bilan"]["destinataires"]), ("enCours", 5))
        self.assertEqual(self.lot()["bilan"]["envoyes"], 2)
        services.envoyer_lot(int(self.pk))
        self.assertEqual(len(mail.outbox), 2)
        self.lot()
        self.assertEqual(self.lot()["etat"], "terminee")
        self.assertEqual(sorted(m.to[0] for m in mail.outbox), [c.email for c in self.contacts])
        self.appeler("post", f"campaigns/{self.pk}/schedule", {}, 409)

    def test_contenu_du_message(self):
        self.lancer()
        self.lot()
        message = mail.outbox[0]
        html = message.alternatives[0].content
        self.assertEqual(message.subject, "Bonjour P0")
        self.assertNotIn("e.example", html)
        self.assertIn("https://e.example/?a=1&b=2", message.body)
        self.assertEqual(message.extra_headers["List-Unsubscribe-Post"], "List-Unsubscribe=One-Click")
        self.assertIn("IN AFRICA", html)
        self.assertEqual(message.extra_headers["From"], "IN AFRICA <notify@inkappi.com>")
        self.assertEqual(message.reply_to, ["contact@inkappi.com"])

    @override_settings(ENVOIS_PAR_HEURE=3)
    def test_la_limite_de_l_hebergeur_est_respectee(self):
        self.assertEqual(self.lancer()["par_heure"], 3)
        self.lot()
        self.assertEqual(self.lot()["bilan"]["envoyes"], 3)
        self.assertEqual(self.lot()["bilan"]["envoyes"], 3)
        attente = Campagne.objects.get(pk=self.pk).prochain_lot_le - timezone.now()
        self.assertGreater(attente, timedelta(minutes=59))
        Destinataire.objects.filter(etat="envoye").update(traite_le=timezone.now() - timedelta(minutes=61))
        self.assertEqual(self.lot()["etat"], "terminee")
        self.assertEqual(len(mail.outbox), 5)

    def test_desabonnement_pendant_l_envoi(self):
        self.lancer()
        self.lot()
        desabonner(self.admin, self.contacts[2])
        Suppression.objects.create(email=self.contacts[3].email, raison="plainte")
        bilan = self.lot()["bilan"]
        self.assertEqual((bilan["envoyes"], bilan["ignores"]), (2, 2))

    def test_pause_reprise_arret(self):
        self.lancer()
        self.lot()
        self.assertEqual(self.appeler("post", f"campaigns/{self.pk}/pause")["etat"], "enPause")
        self.assertEqual(self.lot()["bilan"]["envoyes"], 2)
        self.appeler("post", f"campaigns/{self.pk}/resume")
        self.assertEqual(self.lot()["bilan"]["envoyes"], 4)
        self.assertEqual(self.appeler("post", f"campaigns/{self.pk}/cancel")["etat"], "annulee")
        self.appeler("post", f"campaigns/{self.pk}/resume", statut=409)
        self.assertEqual(self.appeler("get", f"campaigns/{self.pk}/recipients?etat=annule")["total"], 1)

    def test_une_pause_arrete_le_lot_en_cours(self):
        Campagne.objects.update(par_lot=5)
        self.lancer()
        envoyer = services.expedition.Tournee.envoyer

        def puis_suspendre(tournee, *args):
            envoyer(tournee, *args)
            Campagne.objects.update(etat="enPause")

        with patch.object(services.expedition.Tournee, "envoyer", puis_suspendre):
            campagne = self.lot()
        self.assertEqual((campagne["etat"], campagne["bilan"]["envoyes"]), ("enPause", 1))

    def test_cron_s_arrete_quand_il_n_y_a_rien_a_faire(self):
        with patch("apps.campaigns.management.commands.moteur.time.sleep") as attendre:
            call_command("moteur", duree=240)
            self.lancer()
            call_command("moteur", duree=30)
        attendre.assert_not_called()
        self.assertEqual(len(mail.outbox), 2)

    def test_cron_enchaine_les_lots_proches(self):
        self.lancer()

        def avancer_l_horloge(_):
            Campagne.objects.update(prochain_lot_le=timezone.now())

        with patch("apps.campaigns.management.commands.moteur.time.sleep", side_effect=avancer_l_horloge):
            call_command("moteur", duree=240)
        self.assertEqual(len(mail.outbox), 5)
        self.assertEqual(Campagne.objects.get(pk=self.pk).etat, "terminee")

    def test_programmation_fige_le_message(self):
        quand = timezone.now() + timedelta(hours=1)
        self.assertEqual(self.lancer(quand=quand.isoformat())["etat"], "programmee")
        Modele.objects.update(objet="Changé")
        services.demarrer_programmees()
        self.assertEqual(self.appeler("get", f"campaigns/{self.pk}")["etat"], "programmee")
        Campagne.objects.update(programmee_pour=timezone.now())
        services.demarrer_programmees()
        self.lot()
        self.assertEqual(mail.outbox[0].subject, "Bonjour P0")

    def test_annuler_une_programmation_rend_le_brouillon(self):
        self.lancer(quand=(timezone.now() + timedelta(hours=1)).isoformat())
        self.assertEqual(self.appeler("post", f"campaigns/{self.pk}/cancel")["etat"], "brouillon")

    def test_date_passee_refusee(self):
        quand = (timezone.now() - timedelta(minutes=1)).isoformat()
        self.assertEqual(
            self.appeler("post", f"campaigns/{self.pk}/schedule", {"quand": quand}, 409)["code"], "dateFuture"
        )

    def test_modele_supprime(self):
        self.appeler("delete", f"templates/{self.modele.pk}", statut=204)
        self.assertIsNone(self.appeler("get", f"campaigns/{self.pk}")["message"])
        self.appeler("post", f"campaigns/{self.pk}/schedule", {}, 409)

    @override_settings(EXIGER_DOMAINE_VERIFIE=True, EXPEDITEUR_EMAIL="n@news.test.example")
    def test_domaine_verifie_exige(self):
        erreur = self.appeler("post", f"campaigns/{self.pk}/schedule", {}, 409)
        self.assertEqual(erreur["code"], "domaineNonVerifie")
        Domaine.objects.create(nom="news.test.example", spf=True, dkim=True, dmarc=True)
        self.lancer()

    def test_envoi_de_test(self):
        adresses = {"adresses": ["moi@test.example"]}
        self.assertIsNotNone(self.appeler("post", f"campaigns/{self.pk}/test", adresses)["testee_le"])
        self.assertEqual(mail.outbox[0].subject, "Bonjour Aline")
        self.appeler("post", f"campaigns/{self.pk}/test", {"adresses": ["a@b.example"] * 6}, 400)

    def test_un_seul_envoi_par_contact(self):
        self.lancer()
        campagne = Campagne.objects.get(pk=self.pk)
        with self.assertRaises(IntegrityError), transaction.atomic():
            Destinataire.objects.create(campagne=campagne, contact=self.contacts[0], email="autre@test.example")

    def test_erreurs_du_serveur_mail(self):
        self.lancer()
        chemin = "django.core.mail.message.EmailMessage.send"
        with patch(chemin, side_effect=SMTPServerDisconnected("coupé")):
            self.assertEqual(self.lot()["bilan"]["envoyes"], 0)
        self.assertEqual(Destinataire.objects.filter(etat="enAttente").count(), 5)
        self.assertLess(Campagne.objects.get(pk=self.pk).prochain_lot_le, timezone.now() + timedelta(minutes=2))

        refus = SMTPRecipientsRefused({"x": (550, b"5.1.1 inconnu")})
        with patch(chemin, side_effect=refus):
            self.assertEqual(self.lot()["bilan"]["rebonds"], 2)
        self.assertEqual(Contact.objects.filter(statut="rebond").count(), 2)

        politique = SMTPRecipientsRefused({"x": (550, b"5.7.1 IP en liste noire")})
        with patch(chemin, side_effect=politique):
            for _ in range(6):
                campagne = self.lot()
        self.assertEqual(campagne["etat"], "terminee")
        self.assertEqual(Destinataire.objects.filter(etat="echec").count(), 3)
        self.assertEqual(Contact.objects.filter(statut="rebond").count(), 2)

    def test_un_envoi_interrompu_n_est_pas_repete(self):
        self.lancer()
        Destinataire.objects.filter(contact=self.contacts[0]).update(
            etat="enEnvoi", traite_le=timezone.now() - timedelta(hours=1)
        )
        for _ in range(3):
            self.lot()
        self.assertNotIn("c0@test.example", [m.to[0] for m in mail.outbox])
        self.assertEqual(Campagne.objects.get(pk=self.pk).etat, "terminee")


class SuiviTest(CampagnePrete):
    def setUp(self):
        super().setUp()
        Campagne.objects.update(par_lot=5)
        self.lancer()
        self.lot()
        self.client.credentials()
        self.message = mail.outbox[0].alternatives[0].content
        self.destinataire = Destinataire.objects.get(email=mail.outbox[0].to[0])

    def chemin(self, motif):
        return re.search(rf"http://localhost:8000(/{motif}/[^\"]+)", self.message).group(1)

    def bilan(self):
        self.connecter(self.admin)
        return self.appeler("get", "stats?jours=30")["total"]

    def test_clic_et_ouverture(self):
        self.assertEqual(self.client.get(self.chemin("o")).headers["Content-Type"], "image/gif")
        reponse = self.client.get(self.chemin("t"))
        self.assertEqual(reponse.headers["Location"], "https://e.example/?a=1&b=2")
        self.client.get(self.chemin("t"))
        bilan = self.bilan()
        self.assertEqual((bilan["ouverts"], bilan["cliques"]), (1, 1))
        self.assertEqual(Evenement.objects.filter(type="clique").count(), 2)

    def test_jeton_falsifie(self):
        self.assertEqual(self.client.get(self.chemin("t") + "x").status_code, 404)
        ouverture = self.chemin("o").removeprefix("/o/")
        self.assertEqual(self.client.post(f"/u/{ouverture}").status_code, 404)

    def test_desabonnement_en_un_clic(self):
        chemin = self.chemin("u")
        self.assertContains(self.client.get(chemin), "Me désabonner")
        self.assertEqual(self.bilan()["desabonnes"], 0)
        self.client.credentials()
        reponse = self.client.post(chemin, "List-Unsubscribe=One-Click", content_type="application/x-www-form-urlencoded")
        self.assertContains(reponse, "Vous êtes désabonné")
        self.assertEqual(self.bilan()["desabonnes"], 1)
        self.assertEqual(Contact.objects.get(email=self.destinataire.email).statut, "desabonne")

    @override_settings(DOMAINE_RETOURS="retours.test.example")
    def test_rebond_et_plainte_par_retour(self):
        adresse = jetons.adresse_retour(self.destinataire.pk)
        rebond = (
            b'Content-Type: multipart/report; report-type=delivery-status; boundary="b"\r\n\r\n'
            b"--b\r\nContent-Type: text/plain\r\n\r\nx\r\n"
            b"--b\r\nContent-Type: message/delivery-status\r\n\r\nReporting-MTA: dns; x\r\n\r\n"
            b"Final-Recipient: rfc822; x\r\nStatus: %s\r\n\r\n--b--\r\n"
        )
        self.assertEqual(traiter(adresse.replace("retour-", "retour-9"), rebond % b"5.1.1"), "ignore")
        self.assertEqual(traiter(adresse, rebond % b"4.2.2"), "ignore")
        self.assertEqual(traiter(adresse, rebond % b"5.7.1"), "ignore")
        self.assertEqual(traiter(adresse, rebond % b"5.1.1"), "rebond")
        plainte = b'Content-Type: multipart/report; report-type=feedback-report; boundary="b"\r\n\r\n--b--\r\n'
        autre = Destinataire.objects.exclude(pk=self.destinataire.pk).first()
        self.assertEqual(traiter(jetons.adresse_retour(autre.pk), plainte), "plainte")
        bilan = self.bilan()
        self.assertEqual((bilan["rebonds"], bilan["plaintes"]), (1, 1))
        self.assertEqual(Contact.objects.get(email=autre.email).statut, "plainte")
