import tempfile
from io import StringIO
from pathlib import Path
from unittest.mock import patch

from django.core import mail
from django.core.management import CommandError, call_command
from django.test import TestCase, override_settings

from apps.delivery.models import Domaine

BON = {"spf": True, "dkim": True, "dmarc": True}


class VerifierEnvoiTest(TestCase):
    def verifier(self, dns=BON, **options):
        sortie = StringIO()
        with patch("apps.delivery.services.dns.controler", return_value=dns):
            call_command("verifier_envoi", stdout=sortie, **options)
        return sortie.getvalue()

    def test_tout_est_pret(self):
        for _ in range(2):
            self.assertEqual(self.verifier().count("OK"), 2)
        self.assertTrue(Domaine.objects.get().spf)
        self.assertEqual(mail.outbox, [])
        self.verifier(envoyer="x@test.example")
        self.assertEqual(mail.outbox[0].to, ["x@test.example"])
        self.assertEqual(mail.outbox[0].from_email, "IN AFRICA <notify@inkappi.com>")

    @override_settings(LIRE_RETOURS=True)
    def test_chaque_souci_est_nomme(self):
        with patch("apps.delivery.boite.imaplib.IMAP4_SSL", side_effect=OSError("coupé")):
            with self.assertRaises(CommandError):
                self.verifier()
        with self.assertRaises(CommandError):
            self.verifier(dns=BON | {"dkim": False})


class SauvegarderTest(TestCase):
    def test_garde_les_dernieres_copies(self):
        with tempfile.TemporaryDirectory() as dossier, self.settings(FICHIERS_ROOT=dossier):
            copies = Path(dossier) / "sauvegardes"
            copies.mkdir()
            for jour in range(10, 30):
                (copies / f"base-202601{jour}-000000.sqlite3").touch()
            with (
                patch("apps.accounts.management.commands.sauvegarder.connection.vendor", "sqlite"),
                patch("apps.accounts.management.commands.sauvegarder.Command.sqlite", lambda _, copie: copie.touch()),
            ):
                call_command("sauvegarder", stdout=StringIO())
            noms = sorted(p.name for p in copies.iterdir())
            self.assertEqual(len(noms), 14)
            self.assertNotIn("base-20260110-000000.sqlite3", noms)
