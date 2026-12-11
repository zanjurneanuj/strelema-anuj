# Strelema Field Connect

Stage 2 practical assessment for the Flutter Developer role at The Strelema.
Built by Anuj Zanjurne.

The app has two sides. Leadership can switch between the 7 political clients and
look at constituency stats and ward reports. Field workers can log citizen
grievances while offline, and the entries sync when the phone is back online.

## Screens

1. **Dashboard / client switcher** - client profile (constituency, voters,
   booths, wards), KPI cards for voter outreach (7D / 30D / 90D), grievances
   resolved vs pending and sentiment breakdown. The Wards tab has a ward summary
   with search, filters (high pending, low outreach) and sorting. Tapping a ward
   opens its report with issue categories, weakest booths and an 8 week
   sentiment trend.
2. **New grievance form** - citizen name, 10 digit mobile, client and ward
   dropdowns, issue category, sentiment chips, up to 3 photos (camera or
   gallery) and notes with voice to text. Every entry is written to SQLite as
   soon as you save it and gets an id like `GRV-SS-1211-0004` (client initials,
   date, sequence). Half filled forms are kept as a draft.
3. **Sync queue** - every saved entry with a Pending Sync / Failed / Synced
   badge. Connectivity is watched with connectivity_plus. Sync Now uploads with
   Dio and shows progress per entry, failed entries can be retried with a tap,
   and auto sync kicks in when the connection comes back.

Login, sign up, forgot password and Google sign in use Firebase Auth. There is
also a Skip button on the login screen if you just want to look around.

## Stack

- Flutter 3.50 / Dart 3.12
- GetX for state, routing and dependency injection
- sqflite for local storage (grievances, drafts, cached dashboard data, user)
- Cloud Firestore for client data, Firebase Auth for login
- Dio for the sync upload, connectivity_plus for network state
- image_picker + flutter_image_compress (photos are kept under 300 KB)
- speech_to_text for the notes field

## Project structure

Modular MVC, one folder per feature:

```
lib/
  core/            shared stuff: database, routes, theme, widgets, validators
  features/
    auth/          login, sign up, forgot password
    splash/
    home/          dashboard, client switcher, ward summary
    client_overview/
    all_wards/
    ward_report/
    grievances/    grievance details and saved entries
    new_entry/     grievance form, photo service
    sync_queue/    queue screen, upload service
```

Each feature has its own `bindings`, `controllers`, `views` and where needed
`models`, `repositories` and `services`. Views only talk to controllers, and
controllers go through repositories for SQLite / Firestore.

## How the offline part works

- Client data is loaded from Firestore and cached in SQLite, so the dashboard
  still opens without internet. On a fresh install with no network it falls back
  to the bundled `asset/data/clients.json`. The same file is used to seed
  Firestore the first time if the `clients` collection is empty.
- A grievance never waits for the network. It goes into SQLite with status
  `pending` first, and the sync queue picks it up later.
- For uploads the local id is used as the Firestore document id. If the same
  entry is sent twice the server answers 409, and the app just marks it as
  synced, so there are no duplicates.
- Timeouts, auth errors and server errors mark the entry as failed with a short
  reason. Losing the connection in the middle of a sync stops the run and leaves
  the rest in the queue.

## Running it

You need the Flutter SDK and an Android device or emulator.

```
git clone <repo-url>
cd strelema
flutter pub get
flutter run
```

The Firebase config for Android (`android/app/google-services.json`) and
`lib/firebase_options.dart` are already in the repo, so it should run as is. To
point it at your own Firebase project, run `flutterfire configure` and enable
Email/Password and Google sign in under Authentication. Google sign in also
needs your debug SHA-1 added in the Firebase console.

Debug APK:

```
flutter build apk --debug
```

The APK ends up in `build/app/outputs/flutter-apk/app-debug.apk`.

## Tests

```
flutter test
```

21 tests across 4 files:

- `validators_test.dart` - email, password, name and confirm password rules
- `grievance_form_test.dart` - mobile number validation and formatting, priority
  suggestion, local id format, draft save / restore
- `grievance_api_test.dart` - upload request (document id + auth token), 409
  handled as a duplicate, readable error messages
- `widget_test.dart` - splash routing and empty login form validation

## Things I would do with more time

- Share the ward report as a PDF and assign field teams from it. I took these
  buttons out for now instead of leaving them half done.
- Open the rear camera every time. On Android, image_picker can't force it, so
  some phones reopen the last used lens.
- Integration tests for the full offline -> sync flow.
