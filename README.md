# fleet_manager

Application mobile de gestion de parc automobile, développée en Flutter dans le cadre du module Développement mobile (Filière IA/DI, Semestre 5, 2026-2027).

## Fonctionnalités

- **Véhicules** : liste, ajout, modification et suppression. Le statut est calculé automatiquement : « en service » si un conducteur est affecté, « disponible » sinon.
- **Conducteurs** : liste, formulaire et affectation à un véhicule.
- **Carburant** : pleins d'un véhicule (litres, coût, kilométrage) avec totaux.
- **Entretiens** : liste et formulaire (type, date, coût, kilométrage, prochaine échéance).
- **Documents** (assurance, visite technique...) avec date d'expiration et état de validité.
- **Notifications locales** de rappel avant chaque échéance (30 jours, 7 jours et le jour même).
- **Tableau de bord** : nombre de véhicules, disponibles, en service, coût du carburant du mois et alertes sur les échéances.

## Captures d'écran

| Véhicules | Formulaire véhicule | Affectation d'un conducteur |
|---|---|---|
| ![Liste des véhicules](docs/screenshots/vehicules.png) | ![Formulaire véhicule](docs/screenshots/formulaire_vehicule.png) | ![Affectation](docs/screenshots/affectation.png) |

| Véhicule avec conducteur | Nouveau conducteur | Carburant |
|---|---|---|
| ![Véhicule avec conducteur](docs/screenshots/vehicule_conducteur.png) | ![Nouveau conducteur](docs/screenshots/conducteur_formulaire.png) | ![Carburant](docs/screenshots/carburant.png) |

| Entretiens | Documents | Notification de rappel |
|---|---|---|
| ![Entretiens](docs/screenshots/entretiens.png) | ![Documents](docs/screenshots/documents.png) | ![Notification](docs/screenshots/notification.png) |

| Tableau de bord |
|---|
| ![Tableau de bord](docs/screenshots/tableau_de_bord.png) |

## Technologies

- Flutter et Dart
- Drift (base de données SQLite locale)
- Provider (accès à la base dans l'application)
- flutter_local_notifications et timezone (rappels)

## Prérequis

- Flutter SDK (voir `flutter --version`)
- Android SDK 37 et NDK 28.2.13676358
- Java 17
- Un téléphone Android avec le débogage USB activé, ou un émulateur

## Installation et lancement

```
git clone https://github.com/rihab-med/fleet_manager.git
cd fleet_manager
flutter pub get
flutter run
```

La première compilation Android peut durer plusieurs minutes. Si le code Drift généré (`app_database.g.dart`) pose problème, le régénérer avec `dart run build_runner build`.

Pour produire l'APK : `flutter build apk --release`. Le fichier est créé dans `build/app/outputs/flutter-apk/app-release.apk`.

## Structure du projet

```
lib/
  data/          base Drift (tables) et dépôts (repositories)
  domain/        modèles métier
  presentation/  écrans (screens), widgets, providers
  services/      service de notifications
  main.dart
```

## Répartition du travail

- **Rihab Mediani** : véhicules, conducteurs, affectation, carburant, tableau de bord, APK
- **Romayssae Chadli** : entretiens, documents, notifications, alertes, vidéo de démonstration

## Notes sur les notifications

Les rappels sont programmés à 9 h au moment de l'enregistrement d'un document ou d'un entretien avec une échéance, et annulés à la suppression. Sur Android 13 ou plus, l'application demande l'autorisation d'afficher des notifications.

## Tests

Les fonctionnalités ont été testées manuellement sur émulateur (Pixel 7, Android 15) et sur téléphone Android. Il n'y a pas encore de tests automatisés.
