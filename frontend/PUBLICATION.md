# Publier Blast sur le Play Store

Identifiant : `tech.inafrica.blast`. Il ne pourra plus changer après le premier envoi.

## 1. Avant de commencer

- Le serveur répond sur `https://blast.inafrica.tech`. L’application ne marche pas sans lui, et Google la teste.
- `https://blast.inafrica.tech/confidentialite` a été relue par IN AFRICA, et l’adresse à joindre y est la bonne (`CONTACT_EMAIL` dans le fichier `.env` du serveur, `contact@inkappi.com` par défaut).
- Un compte Google Play Console existe, de préférence au nom de l’organisation.

## 2. Créer la clé de signature, une seule fois

Dans PowerShell. La commande demande un mot de passe, à garder dans un gestionnaire de mots de passe.

```
& "$env:LOCALAPPDATA\Programs\Android Studio\jbr\bin\keytool.exe" -genkeypair -v -keystore "$HOME\blast-publication.jks" -alias blast -keyalg RSA -keysize 4096 -validity 10000
```

Créer ensuite `android/key.properties`, que Git ignore déjà :

```
storeFile=C:/Users/VOTRE_COMPTE/blast-publication.jks
storePassword=…
keyAlias=blast
keyPassword=…
```

Copier le fichier `.jks` à deux endroits sûrs, jamais dans Git.

## 3. Construire

Augmenter d’abord le numéro après le `+` de `version` dans `pubspec.yaml` : Google refuse un numéro déjà envoyé.

```
flutter build appbundle --release --dart-define=API_URL=https://blast.inafrica.tech
```

Fichier à envoyer : `build/app/outputs/bundle/release/app-release.aab`.

## 4. Remplir la fiche

Textes et images : `android/fastlane/metadata/android/`, en `fr-FR` et `en-US`. Les images restent sur l’ordinateur, Git les ignore.

| Question | Réponse |
| --- | --- |
| Type, prix | Application, gratuite |
| Catégorie | Professionnel |
| Règles de confidentialité | `https://blast.inafrica.tech/confidentialite` |
| Accès à l’application | Accès restreint : donner le compte de test (voir plus bas) |
| Annonces | Non |
| Classification du contenu | Aucun contenu sensible |
| Public cible | 18 ans et plus |
| Actualités, santé, finance, administration publique | Non |
| Création de compte dans l’application | Non, un administrateur crée les comptes |

**Compte de test pour Google.** Créer un compte de rôle « Analyste », sans double authentification. Il ne peut rien envoyer. Le supprimer une fois l’application acceptée, et le recréer à la mise à jour suivante si Google le demande.

**Sécurité des données.** À relire avant de valider :

| Donnée | Collectée | Pourquoi |
| --- | --- | --- |
| Nom, adresse e-mail | Oui | Gestion du compte, fonctionnement de l’application |
| Autres informations sur les personnes (entreprise, poste, lieu des contacts enregistrés) | Oui | Fonctionnement de l’application |
| Photos (images des messages) | Oui, facultatif | Fonctionnement de l’application |
| Fichiers et documents (imports, documents partagés) | Oui, facultatif | Fonctionnement de l’application |
| Actions dans l’application (journal) | Oui | Sécurité, gestion du compte |
| Position, carnet d’adresses du téléphone, publicité, mesure d’audience | Non | |

Données chiffrées pendant l’envoi : oui. Partagées avec des tiers : non, l’hébergeur et le service d’envoi agissent pour IN AFRICA. Suppression sur demande : oui.

## 5. Tester, puis publier

1. **Test interne** : jusqu’à 100 personnes, disponible en quelques minutes. Pour une application réservée à l’équipe, cela peut suffire.
2. **Production** : un compte Console personnel créé après le 13 novembre 2023 doit d’abord faire un test fermé avec 12 personnes pendant 14 jours de suite.

Après le premier envoi, installer l’application depuis le Play Store et vérifier la connexion, l’import d’un fichier et l’envoi d’un message de test.
