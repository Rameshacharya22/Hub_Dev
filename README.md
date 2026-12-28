# HUB

HUB is a connected workforce and security operations platform for employees,
managers, operations teams, and (in a later phase) clients.

This repository currently contains the first Flutter mobile slice: employee
sign-in and password-recovery screens based on the HUB mobile Figma prototype.
Authentication is not connected to a backend yet; the UI reports that clearly
and does not accept demo credentials or simulate a successful sign-in.

## Technology

- Mobile: Flutter and Dart (chosen for this repository)
- Admin web: to be defined
- Backend and database: to be defined; authentication and authorization remain
  backend responsibilities

The supplied project brief recommends Expo/React Native for mobile. Flutter was
selected explicitly for this repository, so this is a deliberate deviation
from that recommendation.

## Run locally

```powershell
flutter pub get
flutter run
```

Run the focused checks with:

```powershell
flutter analyze
flutter test
```

## Project plan

See [docs/00-project-plan.md](docs/00-project-plan.md) for product scope,
architecture guardrails, delivery phases, and acceptance criteria for the
current authentication slice.