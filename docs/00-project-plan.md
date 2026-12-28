# HUB project plan

## Product direction

HUB is one connected platform for workforce and security operations. It evolves
the existing Slair functionality into a platform that connects employees,
managers, sites, shifts, attendance, timesheets, tasks, incidents, hazards,
communication, compliance, clients, and reporting.

The initial product surfaces are:

1. HUB Mobile for guards and employees.
2. HUB Admin for managers and operations teams, planned from the beginning.
3. HUB Client and HUB Command as future surfaces.

The initial roles are Super Admin, Manager, Supervisor, and Guard/Employee.
Client access is future scope. Authorization must be enforced by the backend at
both role and resource level.

## Scope and domain map

The architecture is organized around business domains rather than isolated
screens: AUTH, USERS, ORGANISATION, SITES, ROSTERS, ATTENDANCE, TIMESHEETS,
TASKS, INCIDENTS, HAZARDS, LOGS, FORMS, COMMUNICATION, NOTIFICATIONS, LEAVE,
COMPLIANCE, REPORTING, and future domains including PATROLS, EMERGENCY, ASSETS,
VISITORS, BILLING, and CLIENTS.

The mobile V1 baseline preserves important Slair capabilities: authentication,
employee profile and documents, requests, rosters, attendance, timesheets,
sites, logs, incidents, hazards, tasks, chat, broadcasts, notifications, leave,
forms, visits, help, legal information, and uploads. Admin V1 includes employee,
site, roster, attendance, timesheet, incident, hazard, task, log/form, leave,
communication, and reporting management.

Patrols, SOS, lone-worker protection, NFC checkpoints, client portals, analytics,
payroll integrations, and other future capabilities are not included unless
approved as V1 requirements.

## Technology and architecture decisions

- Mobile UI: Flutter/Dart, explicitly selected for this repository. This
  overrides the project brief's Expo/React Native recommendation for this
  implementation.
- Admin web: React/Next.js + TypeScript remains the brief's direction; not part
  of this mobile slice.
- Backend: API-based; Supabase versus custom NestJS + PostgreSQL is undecided.
- The frontend presents and collects user input. The backend remains the source
  of truth for authentication, validation, permissions, organization/site
  isolation, and business rules.
- Do not invent API routes, database relations, token storage, or authorization
  policies. Resolve these with the backend decision before wiring real
  authentication.

## Delivery sequence

Each feature is delivered as a small vertical slice:

1. Confirm requirement, UX, and acceptance criteria.
2. Identify architecture, data, and API impacts; clarify unresolved decisions.
3. Implement the UI and domain behavior with loading, empty, error, offline,
   unauthorized, forbidden, timeout, and slow-network states as applicable.
4. Add focused automated tests and run analysis/build checks.
5. Review security and privacy implications, then verify manually.
6. Commit the reviewed slice before moving to the next feature.

The order of work is set out in the build plan below. HUB Admin and the shared
backend stay in the long-term scope and are not part of this mobile build.

## Build plan (proposed, awaiting approval)

Sources: the project brief, the Figma pages Final Screens, Style Guide and Dev
Notes, and the existing code in this repository.

### Audit of the existing code

Keep and extend: the feature-first folder layout, `HubApp`, the shared auth
widgets, form validation, and the widget tests.

Correct before adding features:

| Item | Now | Figma |
|---|---|---|
| Primary action colour | `#00565A` | `#004B50` |
| Emergency colour | missing | `#7A0916` |
| Canvas / secondary text | `#F3F4F6` / `#707A82` | `#F4F6F8` / `#637381` |
| Font | platform default | Public Sans |
| Title / section / body / metadata | 24 / 20 / 16 / none | 20 / 18 / 14 / 12 |
| Recovery header | HUB title, no back arrow | Back arrow and "Reset password" |
| Recovery action | "Send reset instructions" | "Send reset link", then "Check your inbox" |
| Sign-in states | validation only | signing in, wrong password, offline |

### Architecture

- `lib/core`: theme tokens, shared widgets (button, card, status chip, list row,
  page header, bottom navigation, confirm dialog, toast).
- `lib/features/<domain>`: `domain` (models and rules), `data` (repository
  interface and demo implementation), `presentation` (screens).
- Screens depend on repository interfaces, so a real backend can replace the
  demo data without rewriting the screens.
- State uses Flutter's built-in `ChangeNotifier`; navigation uses `Navigator`
  with a five-tab shell. No state or routing package is needed at this size.
- The app works from in-memory sample data and says so. It never claims that a
  real SOS, report or attendance record was sent to a server.

### Phases

| Phase | Deliverable | Figma | Done when |
|---|---|---|---|
| 0 | Foundation: tokens, Public Sans, shared widgets, corrected auth screens | M13, Style Guide | Auth screens match Figma and tests pass |
| 1 | App shell: demo sign-in, Home, five tabs, More, sign out | M01 | Every visible link leads somewhere |
| 2 | Major feature 1, attendance: roster, shift details, GPS and QR check-in, on shift, check out, history, error states | M02, M08 | A shift can be completed end to end; failures never mark attendance |
| 3 | Major feature 2, incidents and hazards: list, search, filter, report, photo, confirm, receipt, details | M04, M11 | A submitted report appears in the list; drafts survive errors |
| 4 | Tasks, patrol and SOS | M04, M09, M10 | Patrol summary shows the real result of each checkpoint |
| 5 | Hardening: small and large screens, large text, accessibility, emulator run | all | No overflow; all checks pass on an Android emulator |
| 6 | If time allows: messages, notifications, timesheets, leave, then sites, logs, forms, visits, profile | M03, M05-M07 | Same standard as the phases above |

Until its phase is built, a More item opens a plain "Not available yet" screen.

### Rules that need unit tests

- Check-in needs a matching shift, permission, a connection, and a position
  within 150 m or a matching site QR.
- Net time is gross time minus the confirmed unpaid break.
- An incident needs a site, type, severity and description; a hazard needs a
  site, location, category, risk level and description.
- Starting a patrol clears earlier results; a missed checkpoint needs a reason.
- A task cannot be completed while checklist items remain.

### Design conflicts and proposed resolution

| Conflict in Figma | Proposed resolution |
|---|---|
| Two sign-in designs: M01 and the later, unlinked M13 | Use M13, which puts the password toggle inside the field |
| Home opens Tuesday's shift, but check-in is for Monday's | Open the shift that was actually selected |
| Attendance is called both "Sign in" and "Check in" | Use "Check in/out" for shifts and "Sign in/out" for the account |
| Two reference styles: `INC0248` and `INC-1042` | Use the hyphenated style throughout |
| Demo-only buttons such as "Try an incorrect password" | Leave out; reach those states through real input |

## First slice: employee sign-in and password recovery

Design reference: Figma page `M13 · Employee sign-in & password recovery` in
[the HUB Mobile App Prototype](https://www.figma.com/design/9zF807vQq448fdyvujAQxF/HUB-%E2%80%93-Mobile-App-Prototype).

The first implementation contains:

- Employee sign-in with work email and password.
- Local required/format validation and a password visibility toggle.
- Password-recovery navigation and work-email validation.
- The design's HUB header, help action, neutral canvas, white cards, and dark
  teal primary actions.
- The “Need access?” guidance to use the employee-profile email and contact a
  site supervisor if no invitation was received.
- Explicit unavailable states because no authentication or recovery API has
  been approved or connected.

Acceptance criteria:

- The screen follows the M13 mobile design and remains scrollable when the
  on-screen keyboard is open or on a short device.
- Empty or malformed email and an empty password are rejected before submit.
- Password visibility is user-controlled and has an accessible label.
- Password recovery can be opened and returned from without losing app state.
- A valid form never reports success or sends credentials until a real,
  approved backend integration exists.
- No sample password, access token, or production credential is embedded.
- Widget tests cover the sign-in view, validation, password visibility,
  navigation, and the unconfigured-authentication state.

## Security and quality guardrails

- Use secure authentication/session handling only after the backend contract is
  approved; do not treat frontend checks as an authorization boundary.
- Enforce RBAC, resource-level access, and organization/site isolation on the
  backend.
- Keep secrets out of source control; use private storage and temporary URLs for
  future uploads.
- Validate inputs and files, return safe errors, and plan rate limiting, audit
  logging, dependency scanning, monitoring, and alerting.
- Include accessibility, privacy, reliability, and automated tests in each
  applicable feature slice.

## Open decisions

- Demo sign-in: the current rule is that a valid form never reports success
  without a backend. Phase 1 needs approval for a clearly labelled demo mode.
- Location and QR: simulated inputs with real validation rules (proposed), or
  the device GPS and camera.
- Supabase or custom NestJS + PostgreSQL backend.
- Authentication API, session/token lifecycle, and secure client storage.
- Organization onboarding and account invitation flows.
- Admin web deployment and shared API contract.
