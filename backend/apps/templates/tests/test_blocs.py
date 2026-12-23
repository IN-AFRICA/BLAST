from io import BytesIO

from django.core.files.uploadedfile import SimpleUploadedFile
from django.test import SimpleTestCase
from PIL import Image as Pillow

from apps.templates.bibliotheque import MODELES
from apps.templates.blocs import rendre
from apps.templates.contenu import texte_brut, variables_valides
from common.essais import ApiTest


def texte(contenu):
    return {"type": "texte", "texte": contenu, "alignement": "gauche"}


class RenduTest(SimpleTestCase):
    def test_mise_en_forme(self):
        html = rendre([texte("Un **mot** et *un autre*,\n[ici](https://e.example/?a=1&b=2)\n\n- a\n- b\nfin")])
        self.assertIn("<strong>mot</strong> et <em>un autre</em>,<br>", html)
        self.assertIn('href="https://e.example/?a=1&amp;b=2"', html)
        self.assertEqual(html.count("<li>"), 2)
        self.assertIn(">fin</p>", html)

    def test_mise_en_forme_imbriquee(self):
        for source, attendu in {
            "**mot *fort***": "<strong>mot <em>fort</em></strong>",
            "*a **b** c*": "<em>a <strong>b</strong> c</em>",
            "***d***": "<strong><em>d</em></strong>",
            "2 * 3 ** 4": "2 * 3 ** 4",
            "**<b>** {{prenom|à *vous*}}": "<strong>&lt;b&gt;</strong> {{prenom|à *vous*}}",
        }.items():
            with self.subTest(source):
                self.assertIn(attendu, rendre([texte(source)]))
        lien = rendre([texte("[**ici**](https://e.example/**a**)")])
        self.assertIn('href="https://e.example/**a**"', lien)
        self.assertIn("<strong>ici</strong></a>", lien)

    def test_rien_ne_s_echappe_du_texte(self):
        html = rendre([texte('<img src=x onerror=alert(1)> [x](javascript:alert) "{{prenom|l’ami}}"')])
        self.assertNotIn("<img", html)
        self.assertNotIn("href", html)
        self.assertIn("{{prenom|l’ami}}", html)

    def test_les_modeles_fournis(self):
        for modele in MODELES:
            with self.subTest(modele["cle"]):
                self.assertTrue(variables_valides(modele["objet"]))
                self.assertTrue(texte_brut(rendre(modele["blocs"])))


class BlocsTest(ApiTest):
    def enregistrer(self, *blocs, statut=201, **champs):
        return self.appeler("post", "templates", {"nom": "M", "objet": "O", "blocs": blocs, **champs}, statut)

    def test_le_html_vient_des_blocs(self):
        modele = self.enregistrer(texte("Bonjour"), html="<p>autre</p>")
        self.assertIn("Bonjour", modele["html"])
        self.assertNotIn("autre", modele["html"])
        self.assertEqual(modele["blocs"], [texte("Bonjour")])
        en_html = {"nom": "M", "objet": "O", "html": "<p>x</p>"}
        converti = self.appeler("put", f"templates/{modele['id']}", en_html)
        self.assertEqual((converti["html"], converti["blocs"]), ("<p>x</p>", None))

    def test_un_bloc_incomplet_se_voit_mais_ne_s_enregistre_pas(self):
        for bloc in [
            {"type": "bouton", "texte": "Voir", "lien": "https://"},
            {"type": "bouton", "texte": "", "lien": "https://e.example"},
            {"type": "document", "texte": "Ouvrir", "document": ""},
            {"type": "document", "texte": "Ouvrir", "document": "5b1f8a5e-7d3b-4f43-9d5e-0a4f2f0b9c11"},
            {"type": "image", "image": "javascript:alert(1)"},
            texte("{{inconnue}}"),
        ]:
            with self.subTest(bloc):
                self.enregistrer(texte("ok"), bloc, statut=400)
                rendu = self.appeler("post", "templates/render", {"blocs": [texte("ok"), bloc]})["html"]
                self.assertIn("ok", rendu)
                self.assertNotIn("javascript", rendu)
        self.enregistrer({"type": "inconnu"}, statut=400)
        self.enregistrer({"type": ["titre"]}, statut=400)
        self.enregistrer(statut=400)
        self.appeler("post", "templates", {"nom": "M", "objet": "O"}, 400)

    def test_bibliotheque(self):
        self.assertEqual(len(self.appeler("get", "templates/library")), len(MODELES))

    def televerser(self, contenu, statut=201):
        fichier = SimpleUploadedFile("photo.jpg", contenu)
        reponse = self.client.post("/api/v1/images", {"fichier": fichier}, format="multipart")
        self.assertEqual(reponse.status_code, statut)
        return reponse.data

    def test_une_image_est_allegee_et_perd_ses_donnees(self):
        source, exif = BytesIO(), Pillow.Exif()
        exif[0x010F] = "Appareil"
        Pillow.new("RGB", (3000, 1500), "navy").save(source, "JPEG", exif=exif)
        url = self.televerser(source.getvalue())["url"]
        self.client.credentials()
        reponse = self.client.get(url.removeprefix("http://localhost:8000"))
        self.assertEqual(reponse["Content-Type"], "image/jpeg")
        image = Pillow.open(BytesIO(reponse.content))
        self.assertEqual((image.size, dict(image.getexif())), ((1280, 640), {}))

    def test_une_fausse_image_est_refusee(self):
        self.assertEqual(self.televerser(b"<svg onload=alert(1)>", 400)["code"], "fichierRefuse")
