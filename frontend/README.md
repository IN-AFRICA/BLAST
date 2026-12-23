# Blast, application Flutter

```
flutter pub get
flutter run -d edge
```

L’application parle au serveur Django de l’ordinateur : lancez-le d’abord, voir [backend/README.md](../backend/README.md).

| Appareil | Adresse du serveur |
| --- | --- |
| Web, Windows | `http://localhost:8000` (par défaut) |
| Émulateur Android | `http://10.0.2.2:8000` (par défaut) |
| Téléphone branché en USB | `adb reverse tcp:8000 tcp:8000`, puis `flutter run --dart-define=API_URL=http://localhost:8000` |
| Version mobile publiée | `flutter build apk --dart-define=API_URL=https://…` (obligatoire) |

Sur le web, ouvrez l’application avec `localhost`, pas `127.0.0.1` : sinon le navigateur n’envoie pas le cookie de session. En ligne, l’application web et l’API partagent la même adresse.

## Vérifications

```
flutter analyze
flutter test
```

Les tests n’ont pas besoin du serveur : ils utilisent les données de `test/fictifs/`.
