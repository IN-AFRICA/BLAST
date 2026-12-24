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

Le guide pas à pas est dans [DEPLOIEMENT.md](DEPLOIEMENT.md). Pour fabriquer le zip à poser sur le serveur :

```
cd frontend
flutter build web --release --wasm --no-web-resources-cdn
cd ../backend
pip install brotli
python paquet.py
```

`brotli` ne sert qu’à compresser l’application web sur le poste de travail : le serveur n’en a pas besoin.

Le web est rangé dans `web/v/<empreinte>/`, que le navigateur garde un an. Seul `index.html`, qui désigne la version en cours, est revérifié à chaque visite : une mise à jour est donc visible tout de suite.

Il faut MariaDB 10.5 ou plus. `deploy.sh` installe, met à jour, sauvegarde et programme les tâches :

- toutes les 5 minutes, `moteur --duree 240` envoie les campagnes et s’arrête aussitôt s’il n’y a rien à faire. Une campagne part donc avec 5 minutes de retard au plus ;
- chaque nuit, `sauvegarder` copie la base et garde les 14 dernières copies.

## Envoi des e-mails

`notify@inkappi.com` envoie, `contact@inkappi.com` reçoit les réponses. `python manage.py verifier_envoi` contrôle la boîte et le domaine, et `--envoyer adresse` ajoute un message d’essai. Aucune campagne ne part tant que le domaine n’est pas vérifié.

Une personne dont le consentement ou l’exception est enregistré, à la main ou par import, reçoit d’abord un e-mail qui lui demande de confirmer son inscription. Sans sa réponse, aucune campagne ne lui est envoyée : la loi permet d’écrire aux exceptions (client existant, adresse générale), mais Namecheap exige l’accord de chaque destinataire. La demande peut être renvoyée depuis la fiche, une fois par jour. Pour un consentement prouvé, l’équipe peut s’en passer, à l’ajout, à l’import ou depuis la fiche : `sans_confirmation` le garde avec la preuve. Une exception se confirme toujours. Pendant une campagne, ces demandes prennent au plus la moitié de `ENVOIS_PAR_HEURE`.

Namecheap coupe un script qui dépasse la limite de son offre, comptée pour tout le domaine : 50 messages par heure en Stellar, 200 en Stellar Plus. `ENVOIS_PAR_HEURE` garde Blast en dessous.

Avec `LIRE_RETOURS=True`, le cron lit les avis de non-remise dans la boîte d’envoi et bloque les adresses qui n’existent pas. Il ne touche pas aux autres messages. Les plaintes ne remontent pas : l’hébergeur ne les transmet pas.
