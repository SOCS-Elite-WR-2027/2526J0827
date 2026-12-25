# Wordiva

Wordiva is a Flutter and Material 3 English vocabulary and communication learning
app. It includes a live dictionary, topic lessons with Tamil meanings, communication
practice, vocabulary quizzes, learning progress, and an offline wordbook.

## Run and verify

Run these commands from `Source-Code`:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
flutter run
flutter build apk --release
```

`flutter run` starts on the connected device or the default available target.
For Android, connect a device or start an emulator first. For web, use the Chrome
command above.

## Android launcher icon

The Android launcher icons are generated from
`assets/images/ChatGPT Image Dec 21, 2026, 03_05_36 PM.png` using
`flutter_launcher_icons`. To regenerate them, run
`dart run flutter_launcher_icons` from `Source-Code`.

## Dictionary services

- Dictionary definitions, phonetics, pronunciations, examples, synonyms, and
  antonyms: `https://api.dictionaryapi.dev/api/v2/entries/en/{word}`
- Search suggestions and spelling recommendations: Datamuse
  `https://api.datamuse.com/sug?s={query}&max=6`

Both services are free to use without an API key. Dictionary search terms are
requested from the API rather than searched from a bundled word list. Results
are cached on-device for 24 hours; saved favourites and cached entries remain
available offline. A connection is required for first-time lookups, suggestions,
and pronunciation audio streaming.

## Authentication and account setup

Wordiva uses Firebase Auth for Google Sign-In (`firebase_core`, `firebase_auth`,
and `google_sign_in` on mobile), while local email/password accounts and the
remembered session remain in platform secure storage. Firebase configuration is
supplied at run/build time through `--dart-define` values so no project keys are
committed (see `lib/firebase_options.dart`).

To enable the **Continue with Google** button on `http://localhost:8080`:

1. In Firebase Console, enable the **Google** sign-in provider under
   Authentication > Sign-in method and add `localhost` under
   Authentication > Settings > Authorized domains.
2. In Google Cloud Console > APIs & Services > Credentials, edit the OAuth 2.0
   Web client used by Firebase and add:
   - Authorized JavaScript origins: `http://localhost:8080`
   - Authorized redirect URIs: `http://localhost:8080/__/auth/handler`
3. Run the web app with your Firebase web app configuration:

```powershell
flutter run -d chrome --web-port=8080 `
  --dart-define=FIREBASE_API_KEY=<web-api-key> `
  --dart-define=FIREBASE_AUTH_DOMAIN=<project-id>.firebaseapp.com `
  --dart-define=FIREBASE_PROJECT_ID=<project-id> `
  --dart-define=FIREBASE_APP_ID=<web-app-id> `
  --dart-define=GOOGLE_CLIENT_ID=<web-oauth-client-id>
```

On Android, also register the SHA-1 fingerprint in Firebase and supply
`GOOGLE_CLIENT_ID` (Web client ID) via `--dart-define`. On success, the Google
account is linked with the local user record and persisted as the active session;
on cancellation, popup blocking, network failure, missing configuration, or
Firebase auth errors, a readable message is shown in a SnackBar without changing
the existing UI.

## Local preferences and notifications

Favourites, recent searches, cached dictionary responses, quiz progress, theme,
and the daily-word reminder preference are stored on-device. Wordiva schedules
the daily reminder for 9:00 AM on Android, iOS, and macOS after notification
permission is granted. Web and unsupported desktop targets save the preference
but cannot schedule local notifications.

## Learning content

Eight topic collections and communication scenarios include vocabulary, simple
definitions, Tamil meanings, example sentences, and usage guidance. Topic words
open the live dictionary entry for pronunciation. Quizzes work offline and track
scores locally.
