from celery import shared_task

from . import services


@shared_task
def avancer_campagnes():
    services.demarrer_programmees()
    for pk in services.campagnes_dues():
        envoyer_lot.delay(pk)


@shared_task
def envoyer_lot(pk):
    services.envoyer_lot(pk)
