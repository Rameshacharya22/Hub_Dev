# HUB

HUB is a mobile app for security guards: rosters, attendance, incident and
hazard reports, tasks, patrols and team messages in one place. It follows the
[HUB mobile prototype in Figma](https://www.figma.com/design/9zF807vQq448fdyvujAQxF/HUB-%E2%80%93-Mobile-App-Prototype).

This is a front-end demo. It uses fictional sample data, sends nothing to a
server, and forgets changes when it closes. SOS does not contact anyone.

## Features

- **Attendance:** roster, shift details, check-in by GPS (within 150 m) or site
  QR code, on-shift view, check-out with break, and history.
- **Incidents and hazards:** search, filter, report with validation and a sample
  photo, receipt, details and updates.
- **Tasks, patrol and SOS:** checklists, checkpoint scans with missed reasons,
  and an SOS walk-through.
- **Also included:** messages, broadcasts, notifications, timesheets, leave,
  requests, logs, forms, site visits, sites, profile, documents and settings.

## Run it

You need Flutter 3.50 or later.

```powershell
flutter pub get
flutter run
```

On the sign-in screen, tap **Fill in the demo account**, then **Sign in**.

The phone's location, camera, connection and clock are simulated. Change them in
**More > Demo controls** to show errors such as being offline, away from the site
or scanning the wrong code, or to jump to the end of a shift.

## Check it

```powershell
flutter analyze
flutter test
```

- `test/rules_test.dart`: business rules such as the 150 m radius and net hours.
- `test/flows_test.dart`: complete journeys through the app.
- `test/layout_test.dart`: the main screens on a narrow phone, with double-size
  text and on a tablet, plus contrast and tap-target checks.

## Code layout

- `lib/core`: theme, shared widgets and simulated phone services.
- `lib/features/<name>`: `domain` (models and rules), `data` (sample data) and
  `presentation` (screens).
- `lib/app_state.dart`: creates and connects the feature controllers.

See [the project plan](docs/00-project-plan.md) for scope, design decisions and
what is not built. Public Sans is used under the
[SIL Open Font License](assets/fonts/OFL.txt).
