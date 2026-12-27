# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [c89e5b4] - 2026-12-27 15:03:55 IST

- **Progression**: `2264ace` --> `c89e5b4`
- **Old Commit Hash**: `2264ace`
- **New Commit Hash**: `c89e5b4`
- **Timestamp (IST)**: `2026-12-27 15:03:55 IST`
- **Commit Message**: `feat(auth): modern responsive Wordiva login page`

### Progression Summary
Rebuilt the Wordiva login screen with a responsive split brand panel on wide screens and a compact branded header on mobile.
Added email and password validation, a password visibility toggle, a forgot-password reset dialog, signup navigation, and Google sign in with loading and error states.
Introduced a reusable GoogleSignInButton widget and AuthService.resetPassword for local account recovery.
Added widget and service tests covering rendering, validation, visibility toggle, Google auth, password reset, and the wide-screen layout.

### Keylogger Report
The newest log, setup/keylogger/Windows/logs/2026-12-26__13-00-54.log (782 bytes), records prompts asking to implement email and password login, sign up with validation, and functional Google sign in.
The staged login screen, password reset service, and Google sign in button directly match those requested features.
The earlier log 2026-12-26__12-28-15.log covers the initial Wordiva app creation prompts, including an email and password login request.
No root keylogger/ directory exists; all session logs remain under setup/keylogger/Windows/logs/.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
