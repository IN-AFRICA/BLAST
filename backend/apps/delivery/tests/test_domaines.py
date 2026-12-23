from unittest.mock import patch

from django.test import override_settings

from common.essais import ApiTest

ZONE = {
    "news.test.example": ["v=spf1 ip4:192.0.2.10 -all", "autre"],
    "blast._domainkey.news.test.example": ["v=DKIM1; k=rsa; p=CLE"],
    "_dmarc.news.test.example": ["v=DMARC1; p=none"],
}


@override_settings(SERVEUR_IP="192.0.2.10", DKIM_CLE_PUBLIQUE="CLE")
class DomainesTest(ApiTest):
    def test_ajouter_puis_verifier(self):
        domaine = self.appeler("post", "domains", {"nom": "News.test.example"}, 201)
        self.assertFalse(any(e["verifie"] for e in domaine["dns"]))
        self.assertEqual(
            self.appeler("post", "domains", {"nom": "news.test.example"}, 409)["code"], "domaineExistant"
        )
        self.appeler("post", "domains", {"nom": "https://x.example"}, 400)
        with patch("apps.delivery.dns._textes", lambda nom: ZONE.get(nom, [])):
            domaine = self.appeler("post", f"domains/{domaine['id']}/verify")
        self.assertTrue(all(e["verifie"] for e in domaine["dns"]))
        with patch("apps.delivery.dns._textes", lambda nom: []):
            domaine = self.appeler("post", f"domains/{domaine['id']}/verify")
        self.assertFalse(any(e["verifie"] for e in domaine["dns"]))
        self.appeler("delete", f"domains/{domaine['id']}", statut=204)
