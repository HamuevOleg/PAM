# RunBaza - Race Calendar & Carpooling App for Runners

**Course:** PAM (Programarea Aplicațiilor Mobile / Mobile Application Programming)
**Student:** Hamuev Oleg
**Group:** CR-232
**Platform:** iOS (Flutter / Dart)

## Topic

The description below is the product plan. The current Lab 6 build uses a local
TypeScript/Hono API and SQLite. The race catalog is demonstration data. Driver
offers and passenger requests are private records, not confirmed bookings.

RunBaza is a mobile application for amateur runners in Moldova and nearby Romanian cities
(Iași, București). It collects all upcoming running races - road marathons, half marathons,
trail runs, wine-cellar runs, night runs, charity fun runs - into a single, always up-to-date
calendar, and helps runners get to out-of-town starts together by sharing car seats.

Today this information is scattered across organizer websites, ticket platforms
(sporter.md, iTicket, 42km.ro, competi.ro), social media posts and chat groups.
Dates change, registration windows close quietly, and events get cancelled without notice.
RunBaza puts everything in one place on the runner's phone.

## Problem

- There is no single source of truth for running events in the region.
- Registration status (open / closing soon / not yet announced / cancelled) is hard to track.
- Many races take place 15-460 km from Chișinău, and runners without a car struggle to reach them.
- Runners forget registration deadlines and miss early-bird prices.

## Solution - main features

1. **Race index** - a chronological list of all announced races with code, date, name,
   location, distance from Chișinău, available distances (5 / 10 / 21.1 / 42.2 km, ...) and
   registration status.
2. **Race details** - start time and gate (meeting point), entry fee and discounts,
   organizer notes, direct link to the registration / ticket page.
3. **Status board** - clear status codes for every event:
   `Boarding` (registration open, buy now), `Last call` (few places left / closing soon),
   `On time` (date confirmed), `TBA` (announced, no registration yet), `Departed` (past),
   `Cancelled`.
4. **Next departure** - a hero card that always shows the nearest upcoming race and a countdown
   in days.
5. **Transfer (carpooling)** - for every out-of-town race: who drives, departure time and
   pick-up point, how many free seats are left, and who is looking for a seat.
6. **Reminders** - local notifications before registration closes and before race day.
7. **Favourites & personal plan** - mark races you plan to run and see your own season plan.
8. **Search and filters** - by month, distance, city, status and race type (road / trail).
9. **Light and dark theme** following iOS system settings.

## Planned screens

| Screen | Purpose |
|---|---|
| Home / Board | Next departure card, key stats (races, open slots, longest distance, days to next start) |
| Race Index | Scrollable list of all races, grouped by season, with filters |
| Race Details | Full information about one race and the registration button |
| Transfer | Carpool offers and seat requests for a selected race |
| My Plan | Favourite races and personal reminders |
| Settings | Theme, notification preferences, home city |

## Technology stack

- **Flutter** (Dart) - cross-platform UI framework, primary target **iOS**
- **Xcode / iOS Simulator** - build and run on macOS
- State management: Provider and ChangeNotifier (Lab 4)
- Server storage: SQLite with per-user records
- Data source: typed HTTP repositories, TypeScript and Hono API
- Authentication: JWT, local token storage and automatic logout on HTTP 401
- Planned notifications: `flutter_local_notifications`
- Version control: Git / GitHub

## Origin

The idea is based on an existing static web prototype - a "departures board" style race index
for the Chișinău running community. This project re-implements the concept as a native-feeling
mobile application with persistent accounts, personal plans and carpool records.
Offline caching and notifications remain future work.

## Roadmap

- [x] Choose topic, describe the idea (this README)
- [x] Set up Flutter project and iOS build
- [x] UI: Home board and Race Index screens
- [x] Race Details and Transfer screens
- [x] In-memory repository layer and shared personal plan
- [x] HTTP repositories, authentication and persistent server data
- [ ] Notifications and reminders
- [x] Testing, interface redesign and final project demonstration


## Laboratory work

| Lab | Contents | Status |
|---|---|---|
| [Lab 1](Lab1/README.md) | Dart E1-E6, Flutter counter, iOS project, report | Ready |
| [Lab 2](Lab2/README.md) | RunBaza UI, distance screens, animated city illustrations, report | Ready |
| [Lab 3](Lab3/README.md) | Router, five stateful tabs, forms, validation, iOS evidence and defense guide | Ready |
| [Lab 4](Lab4/README.md) | Shared state, repository CRUD, error recovery and redesigned profile | Ready |
| [Lab 5](Lab5/README.md) | Hono backend, real auth, HTTP CRUD, server search and pagination | Ready |
| [Lab 6](Lab6/README.md) | Interface redesign, swipe navigation, account sheet, themes and final report | Ready |

The consolidated report for Labs 2 through 6 is available as
[Word](Lab6/Reports/PAM_L2-L6_HamuevOleg.docx) and
[PDF](Lab6/Reports/PAM_L2-L6_HamuevOleg.pdf).

## Development and CI

The projects use Flutter **3.47.0** and Dart **3.13**. GitHub Actions checks
formatting, static analysis, tests, and an unsigned iOS Simulator build.
`CI passed` succeeds only when every required job succeeds. App lockfiles are
committed so local and CI dependency versions stay consistent.

Work in a separate branch and open a pull request into `main`.

The current app continues in `Lab2/run_baza`. Lab 3 added navigation and forms;
Lab 4 added repository-backed state and profile preferences. Lab 5 replaces the
runtime mocks with HTTP, adds account creation, login and persistent server data.
Start the API before opening the app; see [Lab 5 instructions](Lab5/README.md).
Lab 6 adds the final redesign, swipe navigation, account sheet and appearance
controls. See the [Lab 6 demonstration](Lab6/README.md). Offline caching remains
future work. Lab 2 is preserved in `lab/2-runbaza-ui`.

![RunBaza interface](Lab2/evidence/redesign-2026-09-28/preview.jpg)
