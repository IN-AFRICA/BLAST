# Blast, serveur Django

## Première installation

```
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
python manage.py migrate
python manage.py demo
```

`demo` crée des contacts, des campagnes et trois comptes d’exemple. Leur mot de passe est `blast-demo-2026` :

| Compte | Rôle |
| --- | --- |
| `admin@blast.example` | Administrateur |
| `gestion@blast.example` | Gestionnaire |
| `analyse@blast.example` | Analyste |

Pour un vrai compte administrateur : `python manage.py creer_admin adresse@exemple.com "Nom complet"`.

## Chaque jour

Dans deux terminaux :

```
python manage.py runserver
python manage.py moteur
```

Le moteur envoie les campagnes sans Redis ni Celery. En développement, aucun e-mail ne part : les messages sont écrits dans `backend/courriels/`, y compris les liens d’invitation. La base est un fichier SQLite.

La documentation de l’API est sur http://localhost:8000/api/docs.

## Tests

```
python manage.py test apps --settings=config.settings.test
```

## Production

Réglages `config.settings.prod`, variables décrites dans `.env.example`. Il faut PostgreSQL, Redis, un serveur mail, et :

```
celery -A config worker -Q celery,envoi -l info
celery -A config beat -l info
```
