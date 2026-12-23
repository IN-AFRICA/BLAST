from apps.contacts.models import Tag
from common.essais import ApiTest


def groupe(liaison, *regles):
    return {"liaison": liaison, "regles": list(regles)}


def condition(champ, *valeurs):
    return {"champ": champ, "valeurs": list(valeurs)}


class SegmentsTest(ApiTest):
    def setUp(self):
        super().setUp()
        self.emploi = Tag.objects.create(nom="Emploi")
        self.formation = Tag.objects.create(nom="Formation")
        a = self.creer_contact("a@test.example", secteur="Mines", ville="Kolwezi", entreprise="École du Plateau")
        b = self.creer_contact("b@test.example", secteur="Mines", ville="Goma", consenti=False)
        self.creer_contact("c@test.example", secteur="ONG", ville="Kolwezi")
        a.tags.set([self.emploi, self.formation])
        b.tags.set([self.formation])

    def compter(self, regles):
        audience = self.appeler("post", "segments/preview", {"regles": regles})
        return audience["total"], audience["joignables"]

    def test_et_ou_sauf(self):
        mines, kolwezi = condition("secteur", "Mines"), condition("ville", "Kolwezi")
        self.assertEqual(self.compter(groupe("toutes", mines, kolwezi)), (1, 1))
        self.assertEqual(self.compter(groupe("auMoinsUne", mines, kolwezi)), (3, 2))
        self.assertEqual(self.compter(groupe("aucune", mines)), (1, 1))
        self.assertEqual(self.compter(groupe("toutes", mines, groupe("aucune", kolwezi))), (1, 0))

    def test_tags_sans_doublon(self):
        self.assertEqual(self.compter(groupe("toutes", condition("tag", "Emploi", "Formation"))), (2, 1))
        self.assertEqual(self.compter(groupe("aucune", condition("tag", "Emploi"))), (2, 1))

    def test_texte_sans_accents(self):
        self.assertEqual(self.compter(groupe("toutes", condition("entreprise", "ECOLE"))), (1, 1))

    def test_regles_refusees(self):
        profond = condition("secteur", "Mines")
        for _ in range(7):
            profond = groupe("toutes", profond)
        for regles in [
            {},
            [],
            groupe("toutes"),
            condition("secteur", "Mines"),
            groupe("xor", condition("secteur", "Mines")),
            groupe("toutes", condition("statut", "actif")),
            groupe("toutes", condition("secteur")),
            groupe("toutes", {"champ": "secteur", "valeurs": [{"a": 1}]}),
            profond,
        ]:
            with self.subTest(regles=regles):
                self.appeler("post", "segments/preview", {"regles": regles}, 400)

    def test_enregistrer_et_supprimer(self):
        regles = groupe("toutes", condition("secteur", "Mines"))
        segment = self.appeler("post", "segments", {"nom": "Mines", "regles": regles}, 201)
        self.assertEqual(segment["audience"], {"total": 2, "joignables": 1})
        self.appeler("put", f"segments/{segment['id']}", {"nom": "M", "regles": regles})
        self.appeler("delete", f"segments/{segment['id']}", statut=204)
        self.assertEqual(self.appeler("get", "segments"), [])
