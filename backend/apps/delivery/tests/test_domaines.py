from unittest.mock import patch

from django.test import override_settings

from apps.delivery.dns import controler
from common.essais import ApiTest

ZONE = {
    "news.test.example": ["v=spf1 ip4:192.0.2.10 -all", "autre"],
    "blast._domainkey.news.test.example": ["v=DKIM1; k=rsa; p=CLE"],
    "_dmarc.news.test.example": ["v=DMARC1; p=none"],
}


@override_settings(SPF_AUTORISE="ip4:192.0.2.10", DKIM_SELECTEUR="blast", DKIM_CLE_PUBLIQUE="CLE")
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

    @override_settings(SPF_AUTORISE="include:spf.hote.example", DKIM_SELECTEUR="default", DKIM_CLE_PUBLIQUE="")
    def test_domaine_gere_par_l_hebergeur(self):
        zone = {
            "test.example": ["v=spf1 +a +mx +ip4:192.0.2.9 include:spf.hote.example ~all"],
            "default._domainkey.test.example": ["v=DKIM1; k=rsa; p=MIIB+/9;"],
            "_dmarc.test.example": ["v=DMARC1; p=none;"],
        }
        with patch("apps.delivery.dns._textes", lambda nom: zone.get(nom, [])):
            self.assertEqual(controler("test.example"), {"spf": True, "dkim": True, "dmarc": True})
            zone["default._domainkey.test.example"] = ["v=DKIM1; k=rsa; p="]
            zone["test.example"] = ["v=spf1 include:autre.example ~all"]
            self.assertEqual(controler("test.example"), {"spf": False, "dkim": False, "dmarc": True})
