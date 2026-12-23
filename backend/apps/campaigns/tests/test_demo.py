from io import StringIO

from django.core.management import call_command
from django.test import TestCase, override_settings

from apps.campaigns.models import Evenement, TypeEvenement
from apps.portal.models import Document


class DemoTest(TestCase):
    @override_settings(DEBUG=True)
    def test_la_demo_remplit_chaque_ecran(self):
        call_command("demo", stdout=StringIO())
        self.assertEqual(Document.objects.count(), 1)
        types = set(Evenement.objects.values_list("type", flat=True))
        self.assertEqual(types, set(TypeEvenement.values) - {TypeEvenement.PLAINTE})

    def test_la_page_de_confidentialite_est_publique(self):
        with self.settings(CONTACT_DONNEES="donnees@test.example"):
            self.assertContains(self.client.get("/confidentialite"), "mailto:donnees@test.example", count=2)
