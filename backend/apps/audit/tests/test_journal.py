from apps.audit.models import Action, Entree
from apps.audit.services import noter
from common.essais import ApiTest


class JournalTest(ApiTest):
    def test_lecture_filtree_et_non_modifiable(self):
        noter(self.admin, Action.MODELE_ENREGISTRE, "Un modèle")
        page = self.appeler("get", "audit?action=modeleEnregistre")
        self.assertEqual(page["total"], 1)
        self.assertEqual(page["resultats"][0]["auteur"], self.admin.email)
        entree = Entree.objects.first()
        with self.assertRaises(TypeError):
            entree.save()
        with self.assertRaises(TypeError):
            entree.delete()
        self.appeler("delete", "audit", statut=405)
