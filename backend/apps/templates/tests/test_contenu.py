from apps.templates.contenu import nettoyer, personnaliser_html, personnaliser_objet, texte_brut
from common.essais import ApiTest


class ContenuTest(ApiTest):
    def test_nettoyage(self):
        propre = nettoyer(
            '<p onclick="x()" style="color:red;position:fixed">{{prenom|à vous}}</p><script>x()</script>'
            '<a href="javascript:x()">a</a><a href="https://e.example/{{ville}}">b</a><iframe src="x"></iframe>'
        )
        self.assertEqual(
            propre, '<p style="color:red">{{prenom|à vous}}</p><a>a</a><a href="https://e.example/{{ville}}">b</a>'
        )

    def test_personnalisation(self):
        self.assertEqual(personnaliser_html("{{nom}} {{prenom|à vous}}", {"nom": "<b>"}), "&lt;b&gt; à vous")
        self.assertEqual(personnaliser_objet("A {{nom}}\n B", {"nom": "x\r\nBcc: y"}), "A x Bcc: y B")

    def test_texte_brut(self):
        self.assertEqual(
            texte_brut('<h1>Titre</h1><ul><li>Un</li><li>Deux</li></ul><p><a href="https://e.example">Lien</a></p>'),
            "Titre\n\n* Un\n* Deux\n\nLien (https://e.example)",
        )

    def test_api(self):
        modele = self.appeler("post", "templates", {"nom": "M", "objet": "Bonjour {{nom}}", "html": "<p>x</p>"}, 201)
        self.assertEqual(self.appeler("get", f"templates/{modele['id']}")["objet"], "Bonjour {{nom}}")
        for html in ["{{inconnue}}", "{{nom", "nom}}"]:
            self.appeler("post", "templates", {"nom": "M", "objet": "O", "html": html}, 400)
