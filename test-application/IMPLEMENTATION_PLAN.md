# Wordiva — Implementation Plan

## 1. Goal

**Domain:** Wordiva  
**Problem & Solution:** People need an accessible way to improve their knowledge of daily words and use them in everyday situations. Wordiva delivers simple explanations, everyday usage examples, and topic-based practice to build practical communication skills.  
**Outcome:** Learners can search and study a daily word with real-life examples and practice activities, check their understanding through quick topic quizzes, and revisit saved words and progress completely offline.

- **Working folder:** `Source-Code/` (all `flutter` commands run from here)
- **App / Package ID:** `wordiva` / `com.example.wordiva`
- **Platforms:** Android and Web (`--platforms=android,web`)
- **Auth:** None (offline-first, no login required)

---

## 2. Screens & Navigation

### Bottom Navigation Bar (`NavigationBar` — 4 destinations)

1. **Today (`TodayScreen`)** — Featured daily word card, simple meaning, everyday usage preview, quick save/learned actions, streak & daily goal card, and topic shortcuts.
2. **Explore (`ExploreScreen`)** — Live search across words, meanings, and topics with topic and difficulty filter chips.
3. **Practice (`PracticeScreen`)** — Topic-based practice launcher showing question counts, best scores, and quick-start quiz cards.
4. **Saved (`SavedScreen`)** — Revisit bookmarked words with All / Needs Review / Learned filters and recent quiz history.

### Secondary / Pushed Screens

- **Word Detail (`WordDetailScreen`)** — Phonetic guide, part of speech, plain-language meaning, "Everyday Tip", contextual conversation examples, synonyms/antonyms, bookmark & learned toggles, and "Practice this topic" action.
- **Quiz Session (`QuizSessionScreen`)** — Question-by-question understanding check (meaning choice & fill-in-the-blank in everyday context) with instant explanation feedback and score summary.
- **Settings (`SettingsScreen`)** — Light / Dark / System theme toggle, daily word goal setting, and reset local progress action (with confirmation dialog).

---

## 3. Data Model & Offline-First Persistence

### Models

- **`WordItem`**
  - `id` (`String`), `word` (`String`), `phonetic` (`String`), `partOfSpeech` (`String`)
  - `topic` (`WordTopic`: Everyday Conversation, Workplace, Travel, Social & Relationships, Clarity & Expression, Academic)
  - `difficulty` (`WordDifficulty`: Beginner, Intermediate, Advanced)
  - `simpleMeaning` (`String`), `everydayTip` (`String`)
  - `examples` (`List<UsageExample>` — each with `context`, `sentence`, `note`)
  - `synonyms` (`List<String>`), `antonyms` (`List<String>`)
- **`PracticeQuestion`**
  - `id` (`String`), `wordId` (`String`), `topic` (`WordTopic`)
  - `type` (`QuestionType`: `meaningChoice`, `contextBlank`)
  - `prompt` (`String`), `options` (`List<String>`), `correctIndex` (`int`), `explanation` (`String`)
- **`QuizAttempt`**
  - `id` (`String`), `topic` (`WordTopic`), `score` (`int`), `total` (`int`), `completedAt` (`DateTime`)
- **`UserProgress`**
  - `savedWordIds` (`Set<String>`), `learnedWordIds` (`Set<String>`)
  - `streakDays` (`int`), `lastStudiedDate` (`String?` — `YYYY-MM-DD`)
  - `dailyGoal` (`int`, default `3`), `themeMode` (`ThemeMode`)
  - `quizAttempts` (`List<QuizAttempt>`)

### Local Persistence Approach

- **Seed content:** Bundled offline Dart datasets (`seed_words.dart` with 36 everyday words across 6 topics, and `seed_questions.dart` with 30+ topic-based questions). No network calls required.
- **Daily word selection:** Deterministic selection based on the local calendar date so the same daily word appears all day offline without a server.
- **User state storage:** `shared_preferences` (JSON-encoded `UserProgress`) behind a `LocalStorageService` abstraction so Android and Web persist state offline and tests run cleanly with mock/in-memory storage.
- **State management:** Lightweight `ChangeNotifier` (`AppController`) + `ListenableBuilder` / `InheritedNotifier` for minimal dependencies and predictable testability.

---

## 4. Theme & `lib/` File Structure

### Theme (Material 3, Light + Dark)

- `useMaterial3: true` with cohesive seed palette: deep teal primary (`#0F766E`) and warm amber accent (`#D97706` light / `#F59E0B` dark) for streaks, badges, and highlights.
- Distinct `ColorScheme.fromSeed` configurations for light and dark modes with crisp card surfaces (`16px` border radius), readable body scale, and WCAG-friendly contrast.

### Planned `Source-Code/lib/` Layout

```text
Source-Code/lib/
├── main.dart
├── app/
│   ├── theme.dart
│   └── wordiva_app.dart
├── models/
│   ├── practice_question.dart
│   ├── user_progress.dart
│   └── word_item.dart
├── data/
│   ├── seed_questions.dart
│   ├── seed_words.dart
│   └── word_repository.dart
├── services/
│   └── local_storage_service.dart
├── state/
│   └── app_controller.dart
├── screens/
│   ├── explore_screen.dart
│   ├── practice_screen.dart
│   ├── quiz_session_screen.dart
│   ├── saved_screen.dart
│   ├── settings_screen.dart
│   ├── shell_screen.dart
│   ├── today_screen.dart
│   └── word_detail_screen.dart
└── widgets/
    ├── daily_word_card.dart
    ├── empty_state_view.dart
    ├── progress_summary_card.dart
    ├── topic_chip_bar.dart
    └── word_list_tile.dart
```

---

## 5. Milestones & Screenshot Mapping

| Milestone | Scope (commit-ready increment) | Screenshot | Verification |
| :--- | :--- | :--- | :--- |
| **M1** | Material 3 light/dark theme, 4-tab `NavigationBar` shell, `WordivaApp`, `AppController` basics, Today screen with Daily Word card & Settings theme toggle | `assets/screenshots/01-today-dashboard.png` | `flutter analyze` (0 errors), widget test for shell navigation & daily word display |
| **M2** | Full offline word corpus (36 words, 6 topics), `WordRepository`, Explore screen with live search, topic chips, difficulty filter & empty state | `assets/screenshots/02-explore-search.png` | `flutter analyze` (0 errors), unit tests for search/filter & widget test for Explore |
| **M3** | Word Detail screen with phonetics, simple meaning, everyday tip, contextual examples, synonyms/antonyms, bookmark & learned toggles | `assets/screenshots/03-word-detail.png` | `flutter analyze` (0 errors), widget test for detail rendering & bookmark/learned toggle |
| **M4** | Topic-based Practice hub, 30+ practice questions, interactive Quiz Session (meaning choice & context fill-in-the-blank), instant explanations & score summary | `assets/screenshots/04-practice-quiz.png` | `flutter analyze` (0 errors), unit tests for scoring & widget test for quiz flow |
| **M5** | `shared_preferences` offline persistence, Saved screen (All / Needs Review / Learned filters), recent quiz history, streak tracking & reset progress dialog | `assets/screenshots/05-saved-items.png` | `flutter analyze` (0 errors), persistence & streak unit tests + Saved widget test |
| **M6** | Dark mode visual polish, responsive layout tuning (mobile + Chrome wide viewport), semantic accessibility labels & full test pass | `assets/screenshots/06-dark-mode-polish.png` | `flutter analyze` (0 errors), full `flutter test` suite passing |

---

## 6. Verification Strategy

At **every** milestone (M1–M6):

1. Run `flutter analyze` inside `Source-Code/` (must report 0 errors) and paste real output.
2. Run `flutter test` inside `Source-Code/` (must pass) and paste real output.
3. Run `flutter run -d chrome --web-port=8080`, keep Chrome focused and maximized, and capture the milestone screenshot to `assets/screenshots/NN-short-name.png`. If capture fails, record `screenshot not captured`.
4. List changed files, ask for commit approval, and commit via the `commit-progression-changelog-builder` workflow (primary commit + separate `docs(changelog)` commit, then push to `origin`).

**Planned commit checkpoints (target ~20 commits):** Step 1 audit (2), Step 2 plan (2), Step 3 scaffold + first push (2), M1–M6 (12), Step 5 final release & report (2).

---

## 7. Risks & Open Questions

1. **Missing CLI tools:** `flutter` and `adb` (Android SDK) are not currently installed or on `PATH` (checked `PATH` and standard `C:` install locations). Building, analyzing, testing, capturing Chrome screenshots, and generating `.apk`/`.aab` require installing Flutter (and Android SDK for APK/AAB) or adding them to `PATH`.
2. **Git repository layout mismatch:**
   - `test-application/` (where `Source-Code/`, `assets/`, `apk/`, `setup/`, `opencode.json`, `CHANGELOG.md`, and this plan live) has **no `.git` directory**.
   - The parent workspace root (`c:\Users\USER\Desktop\mobile application`) has a `.git` on unborn branch `master` with **no `origin` remote**.
   - The sibling folder `2526J0827/` is a separate cloned repo on branch `main` with `origin` = `https://github.com/SOCS-Elite-WR-2027/2526J0827.git` containing only `README.md`.
   - **Decision needed:** Confirm which repo should be the target `origin` before the first commit and push (never inventing a remote URL).
3. **OpenCode auth/config:** `opencode` CLI (`1.19.6`) and project `opencode.json` exist, but `~/.config/opencode/` is empty and `~/.local/share/opencode/auth.json` is missing.
4. **Keylogger status:** `setup/keylogger/Windows/klog_main.cpp` is source only; `build.ps1` requires the MSVC "Desktop development with C++" workload if not yet built.
5. **Release artifact size:** `.apk` and `.aab` generated in Step 5 will be copied to `apk/` and reported with file sizes, not committed to Git unless explicitly requested.
