import re
from datetime import timedelta
from pathlib import Path
from unittest.mock import patch

from django.conf import settings
from django.core import mail
from django.core.files.uploadedfile import SimpleUploadedFile
from django.test import Client
from django.utils import timezone

from apps.accounts.droits import Role
from apps.accounts.models import Utilisateur
from apps.audit.models import Action, Entree
from apps.campaigns import services as campagnes
from apps.campaigns.models import Campagne, Destinataire, Evenement
from apps.portal.models import CodeAcces, Document
from common.essais import ApiTest

PDF = b"%PDF-1.4 contenu secret"


class PortailTest(ApiTest):
    def setUp(self):
        super().setUp()
        direct = patch("apps.portal.services.en_fond", lambda tache: tache())
        direct.start()
        self.addCleanup(direct.stop)
        self.document = self.ajouter()
        self.visiteur = Client()

    def ajouter(self, nom="contrat.pdf", contenu=PDF, statut=201, **champs):
        fichier = SimpleUploadedFile(nom, contenu)
        donnees = {"nom": "Contrat", "fichier": fichier, **champs}
        reponse = self.client.post("/api/v1/documents", donnees, format="multipart")
        self.assertEqual(reponse.status_code, statut, reponse.data)
        return reponse.data

    @property
    def page(self):
        return f"/portail/d/{self.document['reference']}"

    def envoyer(self, *contacts):
        blocs = [{"type": "document", "texte": "Ouvrir", "document": self.document["reference"]}]
        modele = self.appeler("post", "templates", {"nom": "M", "objet": "O", "blocs": blocs}, 201)
        campagne = self.appeler("post", "campaigns", {
            "nom": "C", "modele": modele["id"], "tous_contacts": True, "segment": None,
            "par_lot": 50, "pause_minutes": 1,
        }, 201)  # fmt: skip
        self.appeler("post", f"campaigns/{campagne['id']}/schedule", {})
        campagnes.envoyer_lot(int(campagne["id"]))
        return Campagne.objects.get(pk=campagne["id"])

    def code(self, page=None, **donnees):
        reponse = self.visiteur.post(page or self.page, donnees)
        demande = re.search(r'name="demande" value="([^"]+)"', reponse.content.decode()).group(1)
        return demande, mail.outbox[-1].subject.split()[0] if mail.outbox else ""

    def entrer(self, **donnees):
        demande, code = self.code(**donnees)
        return self.visiteur.post(self.page, {"demande": demande, "code": code})

    def test_un_destinataire_ouvre_le_document(self):
        contact = self.creer_contact("lea@test.example", prenom="Léa")
        self.envoyer()
        html = mail.outbox[0].alternatives[0].content
        self.assertNotIn("contenu secret", html)
        mail.outbox.clear()

        clic = re.search(r'href="[^"]*(/t/[^"]+)"', html).group(1)
        lien = self.visiteur.get(clic).url.removeprefix(settings.URL_PUBLIQUE)
        accueil = self.visiteur.get(lien).content.decode()
        self.assertIn("l•••@test.example", accueil)
        self.assertNotIn("lea@test.example", accueil)
        self.assertEqual(mail.outbox, [])

        reponse = self.entrer(jeton=lien.partition("?p=")[2])
        self.assertEqual((reponse.status_code, reponse.url), (302, self.page))
        self.assertTrue(reponse.cookies["blast_portail"]["httponly"])
        self.assertContains(self.visiteur.get(self.page), "Contrat")
        fichier = self.visiteur.get(f"{self.page}/fichier")
        self.assertEqual(fichier.content, PDF)
        self.assertIn("no-store", fichier["Cache-Control"])
        self.assertEqual(self.visiteur.get(f"{self.page}/fichier?telecharger")["Content-Disposition"][:10], "attachment")

        detail = self.appeler("get", f"documents/{self.document['id']}")
        self.assertEqual((detail["lecteurs"], detail["destinataires"]), (1, 1))
        vues = self.appeler("get", f"documents/{self.document['id']}/views")
        self.assertEqual((vues["total"], vues["resultats"][0]["contact_id"]), (2, str(contact.pk)))
        histoire = self.appeler("get", f"contacts/{contact.pk}/history")
        self.assertEqual([e["type"] for e in histoire["resultats"]], ["consulte", "consulte", "clique", "envoye"])

    def test_une_adresse_inconnue_ne_recoit_rien_et_ne_l_apprend_pas(self):
        self.creer_contact("lea@test.example")
        self.envoyer()
        mail.outbox.clear()
        inconnue = self.visiteur.post(self.page, {"email": "autre@test.example"}).content.decode()
        self.assertEqual(mail.outbox, [])
        connue = self.visiteur.post(self.page, {"email": "LEA@test.example "}).content.decode()
        self.assertEqual(len(mail.outbox), 1)
        jeton = r'value="[^"]+"'
        self.assertEqual(re.sub(jeton, "", inconnue), re.sub(jeton, "", connue))
        self.assertNotIn("lea@", connue)

    def test_un_message_non_parti_ne_donne_pas_acces(self):
        self.creer_contact("lea@test.example")
        campagne = self.envoyer()
        Destinataire.objects.filter(campagne=campagne).update(etat="ignore")
        mail.outbox.clear()
        self.visiteur.post(self.page, {"email": "lea@test.example"})
        self.assertEqual(mail.outbox, [])

    def test_le_code_resiste_aux_essais(self):
        self.creer_contact("lea@test.example")
        self.envoyer()
        demande, code = self.code(email="lea@test.example")
        faux = f"{(int(code) + 1) % 10**6:06}"
        for _ in range(5):
            self.assertContains(self.visiteur.post(self.page, {"demande": demande, "code": faux}), "pas valable")
        self.assertEqual(self.visiteur.post(self.page, {"demande": demande, "code": code}).status_code, 200)

        for _ in range(4):
            self.visiteur.post(self.page, {"email": "lea@test.example"})
        self.assertEqual(CodeAcces.objects.count(), 3)

    def test_un_code_ne_sert_qu_une_fois_et_expire(self):
        self.creer_contact("lea@test.example")
        self.envoyer()
        demande, code = self.code(email="lea@test.example")
        CodeAcces.objects.update(cree_le=timezone.now() - timedelta(minutes=11))
        self.assertEqual(self.visiteur.post(self.page, {"demande": demande, "code": code}).status_code, 200)
        demande, code = self.code(email="lea@test.example")
        self.assertEqual(self.visiteur.post(self.page, {"demande": demande, "code": code}).status_code, 302)
        self.assertEqual(Client().post(self.page, {"demande": demande, "code": code}).status_code, 200)

    def test_un_document_expire_ou_supprime_se_ferme(self):
        self.creer_contact("lea@test.example")
        self.envoyer()
        self.entrer(email="lea@test.example")
        chemin = f"documents/{self.document['id']}"
        hier = (timezone.now() - timedelta(days=1)).isoformat()
        self.appeler("put", chemin, {"nom": "Contrat", "expire_le": hier})
        self.assertContains(self.visiteur.get(self.page), "indisponible", status_code=404)
        self.assertEqual(self.visiteur.get(f"{self.page}/fichier").status_code, 404)
        self.appeler("put", chemin, {"nom": "Contrat", "expire_le": None})
        self.assertEqual(self.visiteur.get(self.page).status_code, 200)

        coffre = Path(settings.FICHIERS_ROOT) / "documents" / self.document["reference"].replace("-", "")
        self.assertTrue(coffre.exists())
        self.assertNotIn(b"secret", coffre.read_bytes())
        with self.captureOnCommitCallbacks(execute=True):
            self.appeler("delete", chemin, statut=204)
        self.assertFalse(coffre.exists())
        self.assertEqual(self.visiteur.get(self.page).status_code, 404)

    def test_sans_session_le_fichier_reste_ferme(self):
        self.assertEqual(self.visiteur.get(f"{self.page}/fichier").url, self.page)
        self.visiteur.cookies["blast_portail"] = "faux"
        self.assertEqual(self.visiteur.get(f"{self.page}/fichier").status_code, 302)

    def test_l_equipe_peut_verifier_un_document(self):
        Utilisateur.objects.create_user("vue@test.example", "Vue", Role.ANALYSTE, "x")
        self.visiteur.post(self.page, {"email": "vue@test.example"})
        self.assertEqual(mail.outbox, [])
        self.entrer(email="admin@test.example")
        self.assertEqual(self.visiteur.get(f"{self.page}/fichier").content, PDF)
        self.assertFalse(Evenement.objects.exists())
        self.assertTrue(Entree.objects.filter(action=Action.DOCUMENT_CONSULTE).exists())

    def test_les_fichiers_douteux_sont_refuses(self):
        self.assertEqual(self.ajouter("page.html", b"<script>", 400)["code"], "fichierRefuse")
        self.assertEqual(self.ajouter("faux.pdf", b"MZ", 400)["code"], "fichierRefuse")
        with patch("apps.portal.services.TAILLE_MAX", 10):
            self.assertEqual(self.ajouter(statut=413)["code"], "fichierTropGros")
        self.assertEqual(Document.objects.count(), 1)

    def test_droits(self):
        self.connecter(Utilisateur.objects.create_user("vue@test.example", "Vue", Role.ANALYSTE, "x"))
        self.appeler("get", "documents", statut=403)
        self.ajouter(statut=403)
