from celery import shared_task

from . import services


@shared_task
def nettoyer_sessions():
    services.nettoyer_sessions()
