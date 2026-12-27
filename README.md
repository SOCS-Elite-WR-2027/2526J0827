# Wordiva

Wordiva is a Flutter-based English vocabulary and communication practice app focused on daily learning, active recall, and speaking confidence. It uses Material 3, a responsive navigation shell, and local progress tracking to deliver a polished mobile and desktop experience.

## Overview

- **App name:** Wordiva
- **Package ID:** `com.wordiva.wordiva`
- **Platform targets:** Android, iOS, Web, Windows, macOS, Linux (Flutter)
- **Version:** 1.0.0+1

## Features

- **Branded launch experience:** Animated splash screen that transitions into sign-in or restores the main app shell for a signed-in user.
- **Account access:** Responsive Wordiva sign-in and sign-up screens with email validation, password visibility controls, password reset, and Google sign-in.
- **Daily word workflow:** "Today?s Word" view with date navigation (previous/next day), 7-day archive, copy/pronounce actions, and learned tracking.
- **Vocabulary learning:** Browse words, flashcards, favorites, categories, and dictionary lookup with search history/suggestions.
- **Practice arena:** Multiple quiz modes including an 8-question mixed challenge with instant feedback, answer review, and XP/accuracy summary.
- **Quiz navigation:** Functional Next/Previous controls during quizzes, preserved answers when navigating between questions, and a final score screen.
- **Speaking practice:** Scenario-based speaking prompts for real-world communication practice.
- **Progress tracking:** Streaks, XP, mastery, quiz stats, and learning progress views.
- **Responsive UI:** Mobile bottom navigation and wide-screen navigation rail; controls sized for Android phones and desktop.
- **Theme support:** Light/dark/system theme modes.
- **Offline-friendly storage:** Local persistence using Hive/SharedPreferences for progress and study data.

## Technologies

- **Flutter / Dart** (Dart SDK ^3.14.3)
- **Material 3** (`material_ui`)
- **State & app architecture:** Flutter `ChangeNotifier`/controller-based app state
- **Local storage:** `hive`, `hive_flutter`, `shared_preferences`
- **Networking:** `http` (dictionary/API services)
- **Audio/pronunciation:** `audioplayers`
- **Auth packages (integrated dependencies):** `firebase_core`, `firebase_auth`, `google_sign_in`
- **Testing:** `flutter_test`

## Project Structure

```text
test-application/
??? Source-Code/          # Flutter application source
?   ??? lib/              # App code (screens, widgets, state, services, theme)
?   ??? test/             # Widget/unit tests
?   ??? assets/branding/  # Logo/branding assets
?   ??? pubspec.yaml
??? assets/screenshots/   # Project screenshots (add PNG/JPG files here)
??? apk/                  # Built release artifacts (.apk/.aab)
??? setup/                # Project setup/support tooling
```

## Setup

### Prerequisites

- Flutter SDK (stable) installed and on `PATH`
- Dart SDK bundled with Flutter
- Android Studio / Android SDK for Android builds (optional for web/desktop)

Verify your environment:

```powershell
flutter --version
flutter doctor
```

### Install dependencies

```powershell
cd Source-Code
flutter pub get
```

## Run / Execute

### Run on Chrome (quick preview)

```powershell
cd Source-Code
flutter run -d chrome --web-port=8080
```

### Run on Android device/emulator

```powershell
cd Source-Code
flutter run
```

### Run on Windows desktop

```powershell
cd Source-Code
flutter run -d windows
```

## Test & Quality Checks

```powershell
cd Source-Code
flutter analyze
flutter test
```

## Build Release APK

```powershell
cd Source-Code
flutter build apk --release
```

The generated APK is typically at:

```text
Source-Code/build/app/outputs/flutter-apk/app-release.apk
```

If an APK is copied for delivery in this repo, it is placed in:

```text
apk/wordiva-release.apk
```

## Screenshots

Add development screenshots to `assets/screenshots/` and reference them here.

| Screen | Preview |
|---|---|
| Splash / Home | `assets/screenshots/01-splash-home.png` |
| Daily Word | `assets/screenshots/02-daily-word.png` |
| Vocabulary | `assets/screenshots/03-vocabulary.png` |
| Practice Quiz | `assets/screenshots/04-practice-quiz.png` |
| Quiz Result / Progress | `assets/screenshots/05-progress-result.png` |

> Note: Screenshot files are not included in this repository snapshot yet (`assets/screenshots/` currently contains only `.gitkeep`). Add PNGs with the names above (or update the paths) to display them on GitHub.

## Development Notes

- Main app entry: `Source-Code/lib/main.dart`
- App root/theme/shell: `Source-Code/lib/app/`
- Feature screens: `Source-Code/lib/screens/`
- Shared widgets: `Source-Code/lib/widgets/`
- State/services/models: `Source-Code/lib/state/`, `Source-Code/lib/services/`, `Source-Code/lib/models/`
