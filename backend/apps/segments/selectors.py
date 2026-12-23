from django.db.models import Count, QuerySet

from apps.contacts.models import Contact
from apps.contacts.selectors import joignable

from .regles import compiler


def contacts(regles: dict) -> QuerySet[Contact]:
    return Contact.objects.filter(compiler(regles))


def audience(regles: dict) -> dict[str, int]:
    return contacts(regles).aggregate(total=Count("pk"), joignables=Count("pk", filter=joignable()))
