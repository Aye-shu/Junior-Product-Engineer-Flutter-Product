# Notice 101

A single-screen, bilingual (English and Bangla) university notice board built to the supplied **Notice 101 Assessment Brief**.

## Requirements

- Flutter (stable) with Dart 3
- Android Studio or VS Code with the Flutter extension

## Run the application

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## Project structure

```text
lib/
  app/                         Application and route configuration
  core/
    localization/              Language control
    theme/                     Light and dark themes
  features/
    notices/
      data/                    Mock API and repository
      domain/                  Freezed notice model
      presentation/            Screen and Riverpod controller
        widgets/               Notice cards and loading/empty/error states
assets/
  data/notices.json             Fictional mock notices
  translations/en.json          English UI strings
  translations/bn.json          Bangla UI strings
```

## Implemented requirements

- All and Unread filters with an unread count.
- Category chips for Classes, Exams and General.
- Notices expand in place; no separate detail screen.
- Opening an unread notice immediately updates its read state.
- Mark all read and mark-one-read use optimistic updates and rollback on failure.
- A debug switch arms a one-time failure for the next mock request.
- Loading skeletons, empty state, unread-filter caught-up state and retryable error state.
- Pull to refresh.
- Mock API endpoints: `GET /notices`, `GET /notices?filter=unread`, `POST /notices/{id}/read`, and `POST /notices/read-all`.
- Read flags persist locally across application restarts.
- English and Bangla localization, plus system light/dark theme support.

## Mock API and loading demonstration

The mock API is implemented with Dio interceptors; it does not contact a real server. The notice-list GET request waits **5 seconds** so the skeleton state can be verified as required by the assessment's States section. Save requests use a short simulated delay. The debug switch causes the next request to fail once, allowing the load error and save rollback states to be demonstrated.

The mock notice data is fictional and stored in `assets/data/notices.json`.

## Key decisions

- The repository separates the presentation layer from the mock API and local persistence.
- Riverpod manages asynchronous notice state and optimistic updates.
- Freezed provides immutable notice data and generated JSON serialization.
- SharedPreferences stores the read flags so they survive an app restart.
- `go_router` is configured for the single Notices screen; no separate notice-detail route is created.
- User-facing labels are kept in the English and Bangla translation files.

## What is intentionally not included

No real backend, authentication, remote API keys, push notifications, or screens beyond the single notice board are included because they are outside the assessment brief.

## Verification checklist

1. Run `flutter analyze` and `dart format lib test`.
2. Launch the app and confirm skeleton placeholders remain visible during the 5-second initial fetch.
3. Temporarily comment out the mock notice response in `MockNoticeApi` to inspect the empty state.
4. Turn off the device internet connection to inspect the error state, then reconnect and use Retry. The mock itself is local, so the debug switch is the deterministic way to trigger a request failure.
5. Turn on the Debug switch and trigger a notice save to verify rollback and the Retry snackbar. Turn it on before refreshing to verify the load error state.
6. Open an unread notice, restart the app, and confirm its read state remains saved.
7. Verify English and Bangla, and system light and dark themes.

## What could be done with more time

The assessment scope is intentionally kept to the specified mock notice board. Further work would first focus on testing on the target assessment device and capturing the required evidence.

## AI usage log

The following is the project-creation prompt used for this deliverable:

1. "read this pdf . and create the project exactly the way it mention on this pdf dont change or add anything else outside this guideline . make it professionally"
