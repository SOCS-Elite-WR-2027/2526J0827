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

No Firebase project or Firebase SDK is configured in this checkout. The current
authentication service is a device-local adapter: account records (including
salted password hashes) use platform secure storage, while the remembered-session
flag is stored locally. Accounts do not sync between devices, and this is not a
production server identity provider.

The password-reset code is generated locally and displayed in the app because
there is no email-delivery backend. Google Sign-In reports that it is unavailable
until configured. Do not use the local account/reset flow as production Firebase
authentication.

To enable production Firebase Authentication:

1. Create a Firebase project and register the Android and web application IDs.
2. Install the FlutterFire CLI and run `flutterfire configure` from `Source-Code`.
3. Add and initialize `firebase_core` and `firebase_auth` using the generated
   Firebase options; enable Email/Password in Firebase Authentication.
4. Implement the Firebase-backed `AuthService` adapter for registration, sign-in,
   password reset, change-password, session restoration, and sign-out. Replace
   the device-local adapter at app startup. Add Google Sign-In credentials and
   platform configuration before enabling that button.
5. Keep Firebase configuration appropriate to each platform and never commit
   service-account secrets.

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
