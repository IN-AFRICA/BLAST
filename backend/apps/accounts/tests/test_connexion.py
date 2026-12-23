from datetime import timedelta

from django.core import mail
from django.utils import timezone

from apps.accounts import totp
from apps.accounts.droits import Role
from apps.accounts.models import Essais, Session, Utilisateur
from common.essais import ApiTest

MDP = "mdp-solide-1"
WEB = {"HTTP_X_BLAST_CLIENT": "web"}
NATIF = {"HTTP_X_BLAST_CLIENT": "natif"}


class ConnexionTest(ApiTest):
    def setUp(self):
        super().setUp()
        self.client.credentials()

    def poster(self, chemin, donnees=None, entetes=NATIF):
        return self.client.post(f"/api/v1/auth/{chemin}", donnees or {}, format="json", **entetes)

    def login(self, mdp=MDP, email="admin@test.example", entetes=NATIF):
        return self.poster("login", {"email": email, "mot_de_passe": mdp}, entetes)

    def test_connexion_native_puis_renouvellement(self):
        premier = self.login(email=" Admin@Test.example").data
        self.assertEqual(premier["utilisateur"]["role"], "administrateur")
        second = self.poster("refresh", {"renouvellement": premier["renouvellement"]}).data
        self.assertNotEqual(premier["acces"], second["acces"])
        self.assertEqual(
            self.poster("refresh", {"renouvellement": premier["renouvellement"]}).data["code"], "sessionExpiree"
        )
        self.client.credentials(HTTP_AUTHORIZATION=f"Bearer {premier['acces']}")
        self.assertEqual(self.client.get("/api/v1/users").status_code, 401)

    def test_web_garde_le_renouvellement_dans_un_cookie(self):
        reponse = self.login(entetes=WEB)
        self.assertNotIn("renouvellement", reponse.data)
        cookie = reponse.cookies["blast_session"]
        self.assertTrue(cookie["httponly"])
        self.assertEqual(cookie["samesite"], "Strict")
        self.assertEqual(self.poster("refresh", entetes=WEB).status_code, 200)
        self.assertEqual(self.poster("refresh", entetes={}).status_code, 400)

    def test_jetons_jamais_en_clair(self):
        acces = self.login().data["acces"]
        self.assertFalse(Session.objects.filter(acces=acces).exists())

    def test_acces_expire(self):
        acces = self.login().data["acces"]
        Session.objects.update(acces_expire_le=timezone.now() - timedelta(seconds=1))
        self.client.credentials(HTTP_AUTHORIZATION=f"Bearer {acces}")
        self.assertEqual(self.client.get("/api/v1/users").status_code, 401)

    def test_meme_reponse_pour_un_compte_inconnu(self):
        inconnu, faux = self.login(email="x@test.example"), self.login("faux")
        self.assertEqual((inconnu.status_code, inconnu.data), (faux.status_code, faux.data))

    def test_blocage_apres_cinq_echecs(self):
        for _ in range(5):
            self.assertEqual(self.login("faux").status_code, 401)
        self.assertEqual(self.login().data["code"], "tropDEssais")
        Essais.objects.update(bloque_jusqua=timezone.now() - timedelta(seconds=1))
        self.assertEqual(self.login().status_code, 200)

    def activer(self):
        self.connecter(self.admin)
        secret = self.appeler("post", "auth/2fa")["cle"].replace(" ", "")
        self.appeler("put", "auth/2fa", {"code": totp.code(secret, totp.pas_actuel() - 1)}, 204)
        self.client.credentials()
        return secret

    def test_double_authentification(self):
        secret = self.activer()
        self.assertNotIn(secret, Utilisateur.objects.get(pk=self.admin.pk).totp_secret)
        reponse = self.login()
        self.assertEqual(reponse.status_code, 202)
        self.assertNotIn("acces", reponse.data)
        jeton, code = reponse.data["jeton"], totp.code(secret, totp.pas_actuel())
        self.assertEqual(self.poster("code", {"jeton": jeton, "code": code}).status_code, 200)
        self.assertEqual(self.poster("code", {"jeton": jeton, "code": code}).data["code"], "codeInvalide")

    def test_le_mot_de_passe_ne_remet_pas_les_essais_a_zero(self):
        secret = self.activer()
        faux = f"{(int(totp.code(secret, totp.pas_actuel())) + 1) % 1_000_000:06d}"
        for _ in range(5):
            jeton = self.login().data["jeton"]
            self.poster("code", {"jeton": jeton, "code": faux})
        self.assertEqual(self.login().data["code"], "tropDEssais")

    def test_totp_conforme_a_la_rfc(self):
        self.assertEqual(totp.code("GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ", 59 // 30), "287082")

    def test_deconnexion(self):
        self.connecter(self.admin)
        self.appeler("post", "auth/logout", statut=204)
        self.appeler("get", "users", statut=401)


class UtilisateursTest(ApiTest):
    def test_invitation_jusqu_au_mot_de_passe(self):
        self.appeler("post", "users", {"email": "neuf@test.example", "nom": "Neuf", "role": "analyste"}, 201)
        self.appeler("post", "users", {"email": "NEUF@test.example", "nom": "N", "role": "analyste"}, 409)
        lien = next(ligne for ligne in mail.outbox[0].body.splitlines() if ligne.startswith("http"))
        chemin = lien.removeprefix("http://localhost:8000")
        self.assertContains(self.client.get(chemin), "Choisissez votre mot de passe")
        self.assertContains(self.client.post(chemin, {"new_password1": "123", "new_password2": "123"}), "erreur")
        mdp = "un-secret-correct-9"
        self.assertContains(
            self.client.post(chemin, {"new_password1": mdp, "new_password2": mdp}), "Mot de passe enregistré"
        )
        self.assertTrue(Utilisateur.objects.get(email="neuf@test.example").check_password(mdp))
        self.assertEqual(self.client.get(chemin).status_code, 410)

    def test_desactiver_ferme_les_sessions(self):
        autre = Utilisateur.objects.create_user("g@test.example", "G", Role.GESTIONNAIRE, MDP)
        self.connecter(autre)
        self.appeler("get", "contacts")
        jeton = self.client._credentials
        self.connecter(self.admin)
        self.appeler("patch", f"users/{autre.pk}", {"role": "gestionnaire", "actif": False})
        self.client._credentials = jeton
        self.appeler("get", "contacts", statut=401)

    def test_pas_son_propre_compte(self):
        donnees = {"role": "analyste", "actif": True}
        self.assertEqual(self.appeler("patch", f"users/{self.admin.pk}", donnees, 409)["code"], "propreCompte")


class DroitsTest(ApiTest):
    ATTENDU = {
        "contacts": {"administrateur", "gestionnaire"},
        "contacts/export": {"administrateur"},
        "suppressions": {"administrateur", "gestionnaire"},
        "segments": {"administrateur", "gestionnaire"},
        "templates": {"administrateur", "gestionnaire"},
        "campaigns": {"administrateur", "gestionnaire"},
        "stats": {"administrateur", "gestionnaire", "analyste"},
        "audit": {"administrateur"},
        "users": {"administrateur"},
        "domains": {"administrateur"},
    }

    def test_matrice_des_droits(self):
        for role in Role:
            utilisateur = Utilisateur.objects.create_user(f"{role}@test.example", role, role, MDP)
            self.connecter(utilisateur)
            for chemin, roles in self.ATTENDU.items():
                with self.subTest(role=role, chemin=chemin):
                    self.assertEqual(
                        self.client.get(f"/api/v1/{chemin}").status_code, 200 if role in roles else 403
                    )

    def test_toute_vue_declare_un_droit_ou_est_publique(self):
        from config.urls import api

        publiques = {"auth/login", "auth/code", "auth/refresh"}
        for inclusion in api:
            for route in inclusion.url_patterns:
                chemin = str(route.pattern)
                declare = getattr(route.callback.view_class, "droit", None) is not None
                self.assertEqual(declare, chemin not in publiques, chemin)
