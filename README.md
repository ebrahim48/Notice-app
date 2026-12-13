# Notice 101

A small notice board on a single screen. Students see notices, unread ones
stand out, and tapping a notice opens it in place and marks it read straight
away. A failed save rolls back kindly, with Retry.

Flutter 3.44.6 (stable) · Dart 3.12 · Riverpod 3 with codegen · go_router ·
Dio · freezed · easy_localization (English + বাংলা) · light and dark mode.

## Screenshots

All taken on one phone (iPhone 16e simulator) by the integration walkthrough.
Screen recording: [`screenshots/demo_30s.mp4`](screenshots/demo_30s.mp4).

| Notices | Notice opened (in place) | Save failed (rollback) |
|:-:|:-:|:-:|
| <img src="screenshots/02_notices.png" width="220"> | <img src="screenshots/03_notice_opened.png" width="220"> | <img src="screenshots/04_save_failed_rollback.png" width="220"> |
| **Loading** | **Empty** | **Error** |
| <img src="screenshots/01_loading.png" width="220"> | <img src="screenshots/10_empty.png" width="220"> | <img src="screenshots/11_error.png" width="220"> |
| **Unread filter** | **You're all caught up** | **Swipe with Undo** |
| <img src="screenshots/08_unread_filter.png" width="220"> | <img src="screenshots/09_all_caught_up.png" width="220"> | <img src="screenshots/05_swipe_with_undo.png" width="220"> |
| **Dark mode** | **বাংলা** | |
| <img src="screenshots/06_dark_mode.png" width="220"> | <img src="screenshots/07_bangla.png" width="220"> | |

## How to run

```bash
flutter pub get
flutter run
```

Generated files (`*.g.dart`, `*.freezed.dart`) are committed, so the app runs
without a build step. After changing an annotated class, regenerate them:

```bash
dart run build_runner build
```

Checks:

```bash
flutter analyze          # no issues
dart format --set-exit-if-changed lib test integration_test
flutter test             # 23 unit and widget tests
```

Walkthrough on a device or simulator, which also saves every screenshot to
`screenshots/`:

```bash
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/app_walkthrough_test.dart -d <device-id>
```

### Seeing each state

Open the **⋯ menu → Debug switches** for one-shot switches. Each one fires
once, then turns itself off. The mock never fails at random.

| State | How |
|---|---|
| **Loading** | Start the app. The mock API answers after 5 seconds, so the skeletons stay on screen for the whole 5 seconds. |
| **Empty** | In [`mock_notices_adapter.dart`](lib/features/notices/data/mock/mock_notices_adapter.dart), comment out the line marked `EMPTY STATE` (`'notices': notices,`) and restart. Or: Debug switches → *Empty the next load*, then pull to refresh. |
| **Error** | Turn the internet off (airplane mode on a phone; Wi-Fi off on the Mac for a simulator) and start the app. Turn it back on and tap **Retry**. Or: Debug switches → *Fail the next load*, then restart. |
| **Rollback** | Debug switches → *Fail the next save*, then tap an unread notice. It opens, turns read, then rolls back to unread with a *Couldn't mark as read · RETRY* snackbar. Turning the internet off and tapping a notice does the same. |
| **All caught up** | Tap the **Unread** chip, then **Mark all read**. |

## What it does (brief checklist)

**Must have**
- [x] Notices fetched through a repository from a mock API: the local JSON
  file, answered after a 5 s delay, by a **Dio mock adapter**.
- [x] All / Unread filter chips and an unread count badge (on the Unread chip).
  Pull to refresh.
- [x] Optimistic mark-as-read on open, and Mark all read, both rolled back if
  the mock save fails. Double taps are ignored.
- [x] Tapping a notice expands it in place to show the full text. No detail
  screen.
- [x] Read state survives an app restart (`shared_preferences`).
- [x] Mock API keeps read flags in memory, so after a successful save the next
  `GET` returns the new state.

**States:** loading skeletons, empty, error with Retry, and the Unread
filter's friendly "You're all caught up" view. The list, empty, error and
caught-up views all support pull to refresh.

**UI/UX**
- [x] Unread is obvious without colour alone: bold title plus a **New** text
  label; read notices have a regular title and fade back. Screen readers hear
  "Unread" / "Read" and "Tap to open".
- [x] The unread badge counts down the moment a notice is opened.
- [x] A failed save rolls back kindly: the notice is unread again and a
  snackbar offers Retry. No raw error text anywhere.

**Bonus (all three)**
- [x] Category filter chips (Exams, Classes, General).
- [x] Swipe either way to mark read or unread, with Undo.
- [x] Attachment chip when a notice has a link (opens in the browser).

**Stack and rules**
- [x] flutter_riverpod + riverpod_annotation codegen, go_router, dio, freezed.
- [x] `features/notices/{data,domain,presentation}`. Screens never import the
  data layer.
- [x] English and Bangla with easy_localization. No hard-coded user text.
- [x] Colours and spacing come from the theme. Light and dark mode.
- [x] Mock data only, no API keys.

## Mock API

[`MockNoticesAdapter`](lib/features/notices/data/mock/mock_notices_adapter.dart)
is Dio's `HttpClientAdapter`, so the app talks real HTTP to a fake server.

| Call | Returns |
|---|---|
| `GET /notices` | `200 { server_time, notices: [...] }` |
| `GET /notices?filter=unread` | `200`, same shape, only `is_read: false` |
| `POST /notices/{id}/read` | `200 { id, is_read: true }` |
| `POST /notices/read-all` | `200 { updated: <count> }` |
| `POST /notices/{id}/unread` | `200 { id, is_read: false }`, **added** for the swipe-to-unread bonus |

Loads take 5 s (the States section of the brief); saves take 0.6 s, so the
optimistic change is visibly ahead of the server.

## Architecture

```
lib/
  main.dart                  composition root: binds data → domain
  app.dart                   MaterialApp.router, themes, locales
  core/
    debug/                   one-shot debug switches
    network/                 offline-aware Dio interceptor
    router/                  go_router
    storage/                 SharedPreferences provider
    theme/                   palette, spacing, light/dark, theme mode
    widgets/                 StatusView (empty / error / caught up)
  features/notices/
    domain/                  Notice entity, NoticesFailure, repository contract
    data/                    DTOs, mock adapter, remote + local sources, repo impl
    presentation/            controller, filter state, screen, widgets
assets/
  mock/notices.json          12 notices, English + Bangla
  translations/{en,bn}.json
```

How data flows: `NoticesScreen` → `NoticesController` (presentation) →
`NoticesRepository` (domain interface) → `NoticesRepositoryImpl` (data) →
`NoticesRemoteDataSource` → Dio → `MockNoticesAdapter`, plus
`ReadStateLocalDataSource` for the saved read flags.

## Key decisions

- **Repository provider lives in the domain layer.** `noticesRepositoryProvider`
  is declared next to the `NoticesRepository` interface and bound to the
  implementation in `main.dart`. That is what lets every presentation file
  import only `domain/`, never `data/`, and it makes tests swap in a fake with
  one override.
- **Optimistic updates roll back per notice, not by snapshot.** On failure only
  the notice(s) that failed are put back, on the latest state. Anything else
  that changed meanwhile (another notice opened, a refresh) is kept.
- **Double-tap guard in the controller, not the widget.** A notice with a save
  in flight is in `pendingIds`; a second request for it, or for one that is
  already read, does nothing. Mark all read is disabled while it runs.
- **Local storage only records what the server confirmed.** Optimistic flags
  are never written, so a rollback can never be undone by a restart. On load,
  saved flags are merged over the server's (the mock forgets its memory on
  restart).
- **Errors never reach the UI raw.** The repository maps every Dio or parsing
  error to `NetworkFailure` or `ServerFailure`; the screen shows a translated,
  friendly message for each.
- **"Turn off the internet" really works with a local mock.** A Dio
  interceptor checks `connectivity_plus` and fails requests while offline, so
  loads show the error state and saves roll back, as with a real server.
- **Riverpod 3's automatic retry is turned off** (`ProviderScope(retry: ...)`):
  a failed load must show the error state and wait for the user's Retry.
  Riverpod 3 also keeps the previous value through loading and error, so the
  screen decides loading / error / list from `isLoading` and `hasError`, not
  from `value` alone.
- **The open notice stays put under the Unread filter.** Opening a notice marks
  it read, which would make it vanish from the Unread list mid-read. It stays
  until it is closed or the filter changes.
- **Relative time uses the server's clock** (`server_time`), not the device's,
  and is split into a pure `RelativeTime` value (unit-tested) and a localised
  label (Bangla digits and weekday names in Bangla).
- **Mock dates.** The brief's sample uses a time of day only
  (`"09:45:00"`). I used full ISO 8601 timestamps so the list can show
  "2 h ago", "Yesterday" or "Mon" as in the wireframe. The mock shifts all
  dates so the newest notice is always about 40 minutes old, whatever day the
  app runs. The 5 notices from the brief are kept with their ids, texts,
  categories and read flags; 7 more fill the set to 12.
- **The debug switch for loads simulates a dropped connection**, so it shows the
  same "Check your connection" message as airplane mode. Save failures answer
  HTTP 500.
- **freezed 4.0.0-dev.3.** The stable freezed 4.0.3 needs Dart 3.13, and
  freezed 3.x cannot share an analyzer version with the latest
  riverpod_generator. dev.3 is the version that works with the latest stable
  Flutter's Dart 3.12.

## What I cut

- **Server-side Unread filter in the UI.** The mock and repository support
  `GET /notices?filter=unread`, but the chips filter the already-loaded list.
  Re-fetching on every chip tap would show 5 seconds of skeletons each time.
- **A full offline cache of the notices.** Only the read flags are stored.
  Offline at start-up shows the error state, as the brief asks.
- **Generated localisation keys** (`easy_localization:generate`). The keys are
  plain strings; a typo would show the key on screen rather than fail to build.
- **Real device recordings.** Screenshots and the recording come from the
  automated walkthrough on a simulator.

## With more time

- Generated, type-safe translation keys and a test that both JSON files have
  the same keys.
- Golden tests for each state in light, dark, English and Bangla.
- Pagination and a "new notices" banner when a refresh brings new items.
- Sync queue: keep failed saves and replay them when the connection returns,
  instead of asking the user to Retry.
- Live connectivity listening to retry a failed load automatically on
  reconnect.
- CI running analyze, format check and tests on every push.
