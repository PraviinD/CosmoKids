# CosmoKids — Explore, Build & Discover Space

Individual COMP 4768 course project (Fall 2026) for Android, Flutter and Firebase. Built around the instructor-approved proposal. **This directory contains updated source code, not a precompiled/tested release APK.**

## Features

- **Solar System Explorer:** animated orbit overview, all eight planets, Junior/Explorer fact levels and Earth size comparisons.
- **Universe Builder:** create a fictional Sun-centered system of one to five planets, customize names/colors/sizes/orbits, and play/pause the **Flame** animated preview.
- **Saved Universes:** Firebase-authenticated owner-scoped create, list, reopen, edit and delete through Firestore.
- **Missions:** drag-to-reorder planets; Match facts; Orbit mission with a draggable spacecraft or accessible tap selection. Junior/Explorer difficulties.
- **Accounts:** email/password Firebase Authentication, adult self-attestation checkbox, nickname profile and persistent learning-mode setting.
- **Verified Leaderboard:** server-owned answer validation through `submitMission`, transactional one-time points per mission and difficulty, pseudonyms only. Never writes points from Flutter.
- **Daily Space Discovery (additional offline content):** a different curated space object on each local calendar date: planets, moons, comets, stars, galaxies, nebulae, dwarf planets, asteroids and more. Includes a responsive home card and dedicated Junior/Explorer detail screen. Facts have NASA source links; illustrations are not actual astronomical photos.
- **Discovery Questions (additional unranked practice):** 30 AI-assisted, fact-reviewed offline Solar System questions. Difficulty automatically progresses easy → medium → hard after correct answers. There is **no live AI API request or API key**; practice does not award ranked points.

**Optional Universe Passport:** Open **My Universes → View Passport** to see a read-only keepsake of a saved universe (star, planet count, and custom planet names/colours/settings). This uses the existing Universe data; no new Cloud Function, Firestore fields, or rules are needed. The optional **Ask Cosmo AI assistant** (live AI integration) is **not implemented**. The offline question bank is not a live AI API.

## Architecture

| Source | Responsibility |
|---|---|
| `lib/ui/<feature>/widgets` | Views: UI, simple gestures, animations, navigation |
| `lib/ui/<feature>/view_models` | Riverpod ViewModels, displayed state and commands |
| `lib/data/repositories` | App data ownership, validation and conversion of raw service results into domain models; bundled facts/missions and question bank |
| `lib/data/services` | Firebase Auth, Firestore and Cloud Functions SDK boundaries, and planet catalog service |
| `lib/domain/models` | Data models and validation |
| `lib/game` | Independently learned Flame animation |
| `lib/routing` | `go_router` navigation |
| `functions` | JavaScript Firebase Cloud Function, trusted scoring and security tests |

There are no Firebase package imports under `lib/ui` or `lib/data/repositories`. Firebase SDK operations are isolated in `lib/data/services` (with initial Firebase setup in `main.dart` and the generated `firebase_options.dart`). The mission view owns question selection, answers and submission status in its ViewModel. Home and daily discovery use separate ViewModels. See `docs/REQUIREMENTS_AUDIT.md` for an honest assessment and `docs/SECURITY_AUDIT.md` for remaining security risks.

## Firebase configuration

The uploaded project was configured to use:

- Firebase project: `cosmokids-728e1`
- Android application ID: `ca.mun.comp4768.cosmokids`
- Authentication: Email/Password
- Firestore: user-owned universes and profiles; server-only score writes
- Cloud Function: `submitMission` in `us-central1`, Node.js 22

The existing `google-services.json` and `lib/firebase_options.dart` contain public Firebase client configuration; these are **not** Admin SDK service account files. Do not commit private keys or AI API secrets. The source archive does not modify the cloud project automatically.

### Required setup and verification on a Windows development PC

1. Install Flutter and Android SDK, Java 21, Node.js 22, Firebase CLI. Check `flutter doctor` and `node -v`.
2. From this project root run `flutter pub get`, `flutter analyze`, `flutter test`.
3. Check backend tests and dependencies: `cd functions; npm ci; npm test; npm audit --omit=dev; cd ..`. Keep the committed `functions/package-lock.json` synchronized with `package.json`.
4. Run local Firestore tests before deployment: `firebase emulators:exec --only firestore --project cosmokids-728e1 'node --test functions/firestore-rules-check.cjs'`.
5. Fix any errors; ensure the Android app works in the Pixel 9a emulator using `flutter run`.
6. The December 4 Firebase Security Rules and `submitMission` backend were already deployed and live-tested by the student. **This client-only patch does not alter `firestore.rules` or `functions` and does not require redeployment**. Never deploy or change billing unintentionally.
7. Run `flutter clean`, prepare the final repository ZIP according to the course brief, then run `flutter build apk --release` and test `build/app/outputs/flutter-apk/app-release.apk` on Android.

The helper `scripts/verify_cosmokids.ps1` automates checks **without deploying**. Review and use a genuine Git feature branch/PR as described in `docs/APPLY_PATCH.md`.

## Important verification limits

The December 6 patch environment has Node.js 22 and Python but **no Flutter/Dart SDK, Android SDK or Android emulator**. All 13 unchanged JavaScript backend tests and the Python static audit pass here. The newly added Flutter tests and the client release APK **have not been built in this patch environment**; run `flutter analyze`, `flutter test`, and `flutter build apk --release` on Windows. The student confirmed the previous `main` release APK installed and worked on Android; that verification predates the latest client refactor.

## Grading reminders

- The course brief expects 3+ ViewModel/repository tests, a private correctly named Git repo, and instructor/TA access to both GitHub and Firebase. Do not fabricate Git commit history.
- Demonstration video: 10–15 minutes, **your own voice**, show every core feature, changed Firebase data, View→ViewModel→Repository→Service, `flutter test`, and a denied Security Rule operation.
- AI reflection: 1–3 pages **written by the student without AI writing or editing**, describing the tools actually used, actual problems encountered, verification and differences from manual development.
- Code/ZIP/APK/URL due December 7, 2026 at 11:59 p.m.; video/write-up due December 8 at 11:59 p.m. (Newfoundland). No grace days. Keep Firebase running until marks are released.
