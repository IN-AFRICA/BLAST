import imaplib
from unittest.mock import patch

from django.core import mail
from django.core.management import call_command
from django.test import override_settings

from apps.campaigns.models import Campagne, Destinataire, Evenement
from apps.campaigns.tests.test_campagnes import CampagnePrete
from apps.contacts.models import Contact
from apps.delivery.boite import relever
from apps.delivery.retours import traiter_message

# Forme des avis d’Exim, le serveur de cPanel : toujours « 5.0.0 ».
AVIS = """\
From: Mail Delivery System <Mailer-Daemon@hote.example>\r
Content-Type: multipart/report; report-type=delivery-status; boundary="b"\r
\r
--b\r
Content-type: text/plain\r
\r
This message was created automatically by mail delivery software.\r
--b\r
Content-type: message/delivery-status\r
\r
Reporting-MTA: dns; hote.example\r
\r
Action: failed\r
Final-Recipient: rfc822;x@test.example\r
Status: 5.0.0\r
{diagnostic}\r
--b\r
Content-type: message/rfc822\r
\r
Subject: Bonjour\r
{entete}\r
\r
Bonjour\r
--b--\r
"""


class Boite:
    """Boîte IMAP en mémoire."""

    def __init__(self, messages):
        self.messages = dict(enumerate(messages, 1))
        self.vus = set()

    def __call__(self, hote, **options):
        assert options["ssl_context"].check_hostname
        return self

    def __enter__(self):
        return self

    def __exit__(self, *_):
        pass

    def login(self, *acces):
        self.acces = acces

    def select(self, dossier):
        pass

    def uid(self, commande, *args):
        match commande:
            case "SEARCH":
                return "OK", [b" ".join(b"%d" % i for i in self.messages if i not in self.vus)]
            case "FETCH":
                assert args[1] == "(BODY.PEEK[])"
                return "OK", [(b"1 (BODY[] {9}", self.messages[int(args[0])]), b")"]
            case "STORE":
                assert "Seen" not in args[2]
                self.vus.add(int(args[0]))
                return "OK", []


@override_settings(EMAIL_HOST="hote.example", EMAIL_HOST_USER="u", EMAIL_HOST_PASSWORD="p")
class RetoursTest(CampagnePrete):
    def setUp(self):
        super().setUp()
        Campagne.objects.update(par_lot=5)
        self.lancer()
        self.lot()

    def avis(self, rang, diagnostic):
        entete = f"X-Blast-Envoi: {mail.outbox[rang].extra_headers['X-Blast-Envoi']}"
        ligne = f"Diagnostic-Code: smtp; {diagnostic}" if diagnostic else "Remote-MTA: dns; x"
        return AVIS.format(diagnostic=ligne, entete=entete).encode()

    def test_seule_une_adresse_fausse_est_bloquee(self):
        for diagnostic in ["550 5.7.1 rejected as spam", "550-5.7.26 not authenticated", "452 4.2.2 full", ""]:
            self.assertEqual(traiter_message(self.avis(0, diagnostic)), "ignore", diagnostic)
        self.assertEqual(traiter_message(self.avis(0, "550 5.1.1 User unknown")), "rebond")
        faux = self.avis(1, "550 5.1.1 User unknown").replace(b"X-Blast-Envoi: ", b"X-Blast-Envoi: 9")
        self.assertEqual(traiter_message(faux), "ignore")
        self.assertEqual(traiter_message(b"Subject: Bonjour\r\n\r\nUne question"), "ignore")
        self.assertEqual(Contact.objects.filter(statut="rebond").count(), 1)

    def test_la_boite_se_lit_une_seule_fois(self):
        boite = Boite([self.avis(0, "550 5.1.1 inconnu"), self.avis(0, "550 5.1.1 inconnu"), b"x"])
        with patch("apps.delivery.boite.imaplib.IMAP4_SSL", boite):
            self.assertEqual(relever(), 2)
            self.assertEqual(relever(), 0)
        self.assertEqual(boite.acces, ("u", "p"))
        self.assertEqual(Destinataire.objects.filter(etat="rebond").count(), 1)
        self.assertEqual(Evenement.objects.filter(type="rebond").count(), 1)

    def test_port_993_bloque_la_boite_se_lit_par_le_143_chiffre(self):
        for erreur in [ConnectionRefusedError(), TimeoutError()]:
            with (
                patch("apps.delivery.boite.imaplib.IMAP4_SSL", side_effect=erreur),
                patch("apps.delivery.boite.imaplib.IMAP4") as simple,
            ):
                boite = simple.return_value
                boite.__enter__.return_value = boite
                boite.uid.return_value = ("OK", [b""])
                self.assertEqual(relever(), 0)
            noms = [appel[0] for appel in boite.method_calls]
            self.assertLess(noms.index("starttls"), noms.index("login"))
            self.assertTrue(boite.starttls.call_args.args[0].check_hostname)

    @override_settings(LIRE_RETOURS=True)
    def test_une_boite_injoignable_ne_bloque_pas_les_envois(self):
        chemin = "apps.delivery.boite.imaplib.IMAP4_SSL"
        for erreur in [OSError("coupé"), imaplib.IMAP4.error("refusé")]:
            with patch(chemin, side_effect=erreur), self.assertLogs("apps", "ERROR"):
                call_command("moteur", duree=1)
