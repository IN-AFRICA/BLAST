# Mettre Blast en ligne sur cPanel

Adresse : `https://blast.inafrica.tech`. Le zip contient le serveur et l’application web.

## Première installation

1. **Sous-domaine.** Dans cPanel, Domains, créer `blast.inafrica.tech` avec un dossier vide, par exemple `blast.inafrica.tech`. Vérifier ensuite que `https://blast.inafrica.tech` s’ouvre avec le cadenas (SSL/TLS Status).
2. **Base de données.** Dans Manage My Databases, créer une base et un utilisateur, puis lui donner tous les droits sur cette base (ALL PRIVILEGES).
3. **Application.** Dans Setup Python App, Create Application :

   | Champ | Valeur |
   | --- | --- |
   | Python version | 3.14 |
   | Application root | `blast_app` |
   | Application URL | `blast.inafrica.tech` |
   | Application startup file | `passenger_wsgi.py` |
   | Application Entry point | `application` |

4. **Zip.** Avec File Manager, poser `blast-2.0.0.zip` dans le dossier personnel, à côté de `public_html` et jamais dedans.
5. **Installation.** Dans Terminal :

   ```
   cd ~/blast_app && python3 -m zipfile -e ~/blast-2.0.0.zip . && bash deploy.sh
   ```

   Le script crée le fichier `.env`, puis s’arrête.
6. **Réglages.** Remplir les 4 premières lignes de `~/blast_app/.env` : nom de la base et de l’utilisateur, les deux mots de passe, l’adresse postale. Dans File Manager, activer « Show Hidden Files » pour voir ce fichier.
7. **Fin.** Relancer `bash deploy.sh`. Il installe tout, demande l’adresse et le mot de passe du premier administrateur, programme les envois et les sauvegardes, puis contrôle le site.

Essai d’un vrai message, dans Terminal, après avoir ouvert l’environnement avec la commande `source …` affichée en haut de Setup Python App :

```
python manage.py verifier_envoi --envoyer contact@inkappi.com
```

## Mise à jour

Poser le nouveau zip dans le dossier personnel, puis :

```
cd ~/blast_app && bash deploy.sh
```

La base est copiée avant chaque mise à jour. Le `.env`, les documents et la base restent en place.

## À garder ailleurs que sur le serveur

- `CLE_CHIFFREMENT`, dans le `.env` : sans elle, les documents confidentiels sont perdus.
- Le dossier `~/blast_fichiers` : documents, images et copies de la base des 14 derniers jours.

## En cas de souci

Les erreurs du site sont dans `~/blast_app/stderr.log`, celles des envois dans `~/blast_app/moteur.log`.
