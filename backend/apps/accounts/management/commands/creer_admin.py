from getpass import getpass

from django.contrib.auth.password_validation import validate_password
from django.core.exceptions import ValidationError
from django.core.management.base import BaseCommand, CommandError

from apps.accounts.droits import Role
from apps.accounts.models import Utilisateur
from common.texte import email_valide, normaliser_email


class Command(BaseCommand):
    help = "Crée le premier administrateur."

    def add_arguments(self, parser):
        parser.add_argument("email")
        parser.add_argument("nom")

    def handle(self, *args, email, nom, **options):
        email = normaliser_email(email)
        if not email_valide(email):
            raise CommandError("Adresse invalide.")
        if Utilisateur.objects.filter(email=email).exists():
            raise CommandError("Ce compte existe déjà.")
        mot_de_passe = getpass("Mot de passe : ")
        if mot_de_passe != getpass("Encore une fois : "):
            raise CommandError("Les deux mots de passe diffèrent.")
        try:
            validate_password(mot_de_passe, Utilisateur(email=email, nom=nom))
        except ValidationError as erreur:
            raise CommandError(" ".join(erreur.messages)) from None
        Utilisateur.objects.create_user(email, nom, Role.ADMINISTRATEUR, mot_de_passe)
        self.stdout.write(self.style.SUCCESS(f"{email} peut se connecter."))
