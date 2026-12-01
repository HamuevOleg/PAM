# Lab 6: RunBaza project demonstration

The application stays in `Lab2/run_baza`, with its Hono API in `Lab2/server`. Lab 6 updates the existing application rather than creating an unrelated mockup.

## Design

The current SamePace website was reviewed as a reference on 29 November 2026. RunBaza uses a new visual system with warm light surfaces, deep green event posters, lime accents, rounded navigation and original vector track illustrations. Dark mode follows the same hierarchy.

- Home: personal greeting, event and carpool shortcuts, event poster, regional distance illustrations and a short calendar preview.
- Calendar: compact event cards, server search, country filters and pagination.
- Event: large poster, availability, venue, distance selection, participation and carpool links.
- Distance: animated local artwork and practical event details.
- Carpools: destination list with available seats, driver offers and passenger forms.
- Plan: season overview, saved starts, editable participation and removal.
- Profile: runner card, editable personal information, planned season progress and persistent appearance preferences.
- Authentication and forms: shared surfaces, input styling, validation, loading and error handling.

No backend endpoints or persistence contracts were replaced. All visible totals come from loaded server data. The calendar count includes a plus sign when another page is available. Planned kilometers are not completed activity statistics.

## Run on iOS

For a quick launch, double-click `start_server.command`, then `run_ios.command` in this folder. Keep both terminals open.

Start the API in one terminal:

```sh
cd ~/Desktop/PAM/Lab2/server
pnpm install --frozen-lockfile
pnpm start
```

If pnpm is not on PATH, use the installed Node runtime and local dependency:

```sh
export PATH="$HOME/.local/bin:$PATH"
cd ~/Desktop/PAM/Lab2/server
node node_modules/tsx/dist/cli.mjs src/index.ts
```

Start the app in another terminal:

```sh
cd ~/Desktop/PAM/Lab2/run_baza
~/development/flutter/bin/flutter run -d 4528ABEC-4EB2-47AE-AC2A-8A5DA1F029D0
```

The default API address is `http://127.0.0.1:8080`, suitable for the iOS simulator. A physical iPhone requires the Mac's reachable LAN address through `--dart-define=API_BASE_URL=...`.

## Five-minute demonstration

1. Register an account. Explain that registration creates a real backend account and saves a session token.
2. Show the home screen and open an event. Choose 10 or 21.1 km and show the route illustration.
3. Search the calendar for Iași and switch country filters. Clear search before continuing.
4. Add a race to the plan, select distance and pace. Show the updated navigation badge, plan and profile totals.
5. Open carpools. Show the available offers and create a ride or request using the form.
6. Edit name, biography, pace and season goal. Open the account button on the right and switch between light, dark and automatic appearance.
7. Sign out and sign in again. The plan and profile remain on the server.

The vector artwork is an illustration, not GPS navigation. Saving participation creates a personal plan entry; it does not purchase an organizer's race ticket. Carpool forms store offers and requests; they do not provide payment or confirmed seat booking.

## Navigation and account menu

Swipe left or right between the five main tabs. Tapping the bottom navigation uses the same 380 ms slide. Each tab keeps its own navigation stack and scroll position. Detail screens and forms retain native iOS back gestures instead of switching tabs. Vertical scrolling remains independent.

The account button in the top-right corner opens a rounded bottom sheet with profile details, appearance choices, a profile shortcut and confirmed logout. Appearance changes use the existing profile API. A failed save leaves the last saved theme selected and displays an inline error. The sheet adapts to smaller screens and larger text.

The system reduced-motion setting disables timed tab and sheet transitions. The navigation implementation uses the [documented StatefulShellRoute navigator container](https://pub.dev/documentation/go_router/latest/go_router/StatefulShellRoute-class.html).

## Verification

```sh
cd ~/Desktop/PAM/Lab2/run_baza
~/development/flutter/bin/flutter analyze
~/development/flutter/bin/flutter test --concurrency=1
```

The iOS integration scenario uses an isolated test API, including deliberate outage and expired-token checks:

```sh
cd ~/Desktop/PAM/Lab2/server
node node_modules/tsx/dist/cli.mjs test/ios_controller.ts
```

```sh
cd ~/Desktop/PAM/Lab2/run_baza
~/development/flutter/bin/flutter drive \
  --driver=test_driver/lab6_driver.dart \
  --target=integration_test/lab6_test.dart \
  --dart-define=API_BASE_URL=http://127.0.0.1:8090 \
  -d 4528ABEC-4EB2-47AE-AC2A-8A5DA1F029D0
```

Screenshots from this run are stored in `Lab6/evidence/ios`.

### Verified on 29 November 2026

- Static analysis: no issues.
- Unit and widget suite: 158 tests passed, including small screens, dark mode, large text, navigation, forms, HTTP clients and state models.
- iPhone 17 Pro / iOS 26.5: real API registration, search, pagination, saved participation, profile editing, theme change, service outage/retry, token restoration, expiration, login and logout passed.
- Twenty-four screenshots are available in `evidence/ios`; `evidence/redesign-preview.jpg` shows the main screens together.

## Report

- [Word report](Reports/PAM_L6_HamuevOleg.docx)
- [PDF report](Reports/PAM_L6_HamuevOleg.pdf)
- [Consolidated Labs 2 through 6 report (Word)](Reports/PAM_L2-L6_HamuevOleg.docx)
- [Consolidated Labs 2 through 6 report (PDF)](Reports/PAM_L2-L6_HamuevOleg.pdf)

The 16-page report covers the full project, the Lab 6 redesign, swipe navigation, account appearance, real iOS screenshots and recorded verification results.
