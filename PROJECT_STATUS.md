# CosmoKids audited-source status — December 4, 2026

## Before this code patch (user-tested on Windows)

- Android Pixel 9a emulator: working Home, Solar System, Builder, three Space Missions, profile, saved universes and leaderboard.
- Email/password Firebase account and user profile created; Create/Read/Edit/Delete a universe demonstrated in Firestore.
- Deployed `submitMission` awarded 50 points and repeat submission awarded no further points; result, challenge and leaderboard records shown.
- Flutter tests: 12/12 passed twice; `flutter analyze`: no issues found.
- Five local Firestore Security Rules tests passed on previous deployed rules.
- Private GitHub repo and two commits, TA/instructor collaborators and Firebase Viewers confirmed.

## This patch (code changes requiring Windows re-verification)

- MVVM ViewModels added for Home, Planet, Solar and Leaderboard; existing Auth/Profile/Universes views now consume dedicated page state providers.
- Thirty offline, AI-assisted Discovery Questions, easy→medium→hard progression, explanation text, dedicated repository/ViewModel, route and five new Flutter tests.
- Orbit mission now supports dragging a spacecraft to a destination; original tap controls retained.
- Firebase Cloud Function input validation, bounded resource settings, immutable server answer bank and extra Node tests.
- Firestore rules restrict nickname formatting and duplicate planet IDs; Dart validation now rejects duplicate IDs and non-finite numeric settings.
- Expanded emulator security tests, static audit, documentation and updated dependency constraints.
- Old npm package lock removed because it must be regenerated with Firebase Admin 14 / Functions 7 dependencies, which could not be downloaded from here.

## Actually tested in source-patch environment

- 13 pure Node tests: passed (`node --test functions/*.test.js`).
- Node syntax checks: passed for each `.js`/`.cjs` file.
- Static source audit: no failures (`python scripts/static_audit.py`).
- Question bank: 30 unique, correctly sequenced questions checked as JSON.

## Not yet tested after the patch

- `flutter analyze`, `flutter test` (Flutter SDK unavailable here).
- New Android release APK and emulator/physical-device integration.
- Expanded Firestore rules emulator tests and deployed rules (Firebase CLI not available here).
- Upgraded dependencies and `npm audit` (npm registry inaccessible here).
- Live deployment of updated Cloud Function. The prior version remains deployed unless user explicitly redeploys.

Read `docs/REQUIREMENTS_AUDIT.md`, `docs/SECURITY_AUDIT.md`, and `docs/APPLY_PATCH.md` before submission. The optional live Ask Cosmo assistant and Universe Passport are not present; the new offline practice questions are not a live AI model.
