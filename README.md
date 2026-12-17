# fleet_manager

Application mobile de **gestion de parc automobile**, développée en Flutter dans le cadre du module Développement mobile.

## Fonctionnalités

- Véhicules : liste, ajout, détail et modification
- Conducteurs : liste, formulaire et affectation à un véhicule
- Tableau de bord : compteurs, coûts et alertes sur les échéances
- Entretiens : liste et formulaire (type, date, coût, kilométrage, prochaine échéance)
- Documents (assurance, visite technique...) avec date d'expiration
- Notifications locales de rappel avant chaque échéance (30 jours, 7 jours et le jour même)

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

```bash
git clone [adresse du dépôt]
cd fleet_manager
flutter pub get
flutter run
```

La première compilation Android peut durer plusieurs minutes.

## Structure du projet

```
lib/
  data/          base Drift (tables) et dépôts
  domain/        modèles métier
  presentation/  écrans (screens), widgets, providers
  services/      service de notifications
  main.dart
```

## Répartition du travail

- **Rihab** : véhicules, conducteurs, tableau de bord, APK
- **Romayssae** : entretiens, documents, notifications, alertes, vidéo de démonstration

## Notes sur les notifications

Les rappels sont programmés à 9 h au moment de l'enregistrement d'un document ou d'un entretien avec une échéance, et annulés à la suppression. Sur Android 13 ou plus, l'application demande l'autorisation d'afficher des notifications.

