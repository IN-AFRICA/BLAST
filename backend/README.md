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

Le moteur fait partir les campagnes. En développement, aucun e-mail ne part : les messages sont écrits dans `backend/courriels/`, y compris les liens d’invitation. La base est un fichier SQLite.

La documentation de l’API est sur http://localhost:8000/api/docs.

## Documents confidentiels et images

Les documents sont chiffrés avec `CLE_CHIFFREMENT` avant d’être écrits dans `FICHIERS_ROOT` : sans cette clé, ils sont perdus. Il faut donc sauvegarder ensemble la base, ce dossier et la clé.

Un document ne se lit que sur le portail (`/portail`), après un code à 6 chiffres envoyé à une adresse qui a vraiment reçu le message. L’équipe peut aussi l’ouvrir avec l’adresse de son compte, pour vérifier.

Les images des messages sont réduites à 1280 pixels et publiques (`/i/…`) : les messageries doivent pouvoir les afficher.

## Tests

```
python manage.py test apps --settings=config.settings.test
```

## Production

Réglages `config.settings.prod`, variables décrites dans `.env.example`. Il faut MariaDB 10.5 ou plus, ou PostgreSQL.

Avec MariaDB, une seule fois, avant de créer les tables :

```
ALTER DATABASE `nom_de_la_base` CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;
```

Puis :

```
python manage.py migrate
python manage.py createcachetable
```

Les envois sont lancés par cron toutes les 5 minutes. La commande enchaîne les lots pendant 4 minutes au plus, et s’arrête aussitôt s’il n’y a rien à envoyer :

```
*/5 * * * * cd /chemin/backend && /chemin/python manage.py moteur --duree 240
```

Une campagne lancée ou programmée part donc avec 5 minutes de retard au plus.
