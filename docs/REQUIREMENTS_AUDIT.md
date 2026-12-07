> **December 6 follow-up:** a new client-only change set introduces Firebase Auth, Firestore and Cloud Function services; a 35-object offline Daily Space Discovery; a responsive featured card; a detail route; mission question/submission state in a ViewModel; and profile-aware learning mode selection. The original tests and deployed Firebase services remain historical evidence only. The revised client is **NOT yet Flutter-analyzed, tested or release-built on Windows**. See `docs/APPLY_DEC6_FIX.md`. This follow-up takes precedence over any December 4 "pending" statement about this new client code.

# COMP 4768 course-project requirements — CosmoKids source review

Source documents: the supplied `Course Project.pdf` (Fall 2026), approved `CosmoKids_COMP4768_Project_Proposal.pdf`, Lecture 11 MVVM rules, previous demo screenshots and the uploaded Dec. 4 project ZIP. This is a best-effort assessment, not a guaranteed grade. **All newly changed Flutter code must be retested.**

## Six approved core features

| Feature | Source and earlier test evidence | Status after this patch |
|---|---|---|
| Solar System explorer | `lib/ui/explore`, domain facts, animated orbit; Junior/Explorer planet descriptions demonstrated | Present; new ViewModels require Flutter retest |
| Universe builder + Flame | `lib/game/universe_game.dart` extends `FlameGame`, `GameWidget` in Builder; 1–5 planet controls, Play/Pause | Present; test play/pause on Pixel 9a |
| Save/edit/delete universes | `UniverseRepository`, signed-in owner storage; user demonstrated Firestore document creation, editing and deletion | Previously working; duplicate-ID validation tightened; retest |
| Interactive missions | Order, Match, Orbit; added drag-to-destination rocket interaction to Orbit | Existing scoring kept; retest all modes and drag handling |
| Account and learning modes | Email/password + nickname profile Firestore; mode saved to profile; ViewModel now syncs displayed mode with saved profile | Previously working; retest sign-in/out, persisted mode |
| Points and leaderboard | `submitMission` transaction + server answer keys; 50-point award, duplicate prevention and Firestore result shown | Previously deployed; updated code requires separate testing and redeployment |

### Added feature: AI-assisted Discovery Questions
Thirty bundled, reviewed, easy→medium→hard questions with explanations. A correct answer unlocks the next question. This is an **offline and unranked** practice activity, not a live AI API or the proposed optional 'Ask Cosmo AI assistant'. There are no API keys in the Flutter code and no fabricated ranked points. This is an extra feature, not a substitute for any approved core feature. Optional Universe Passport has been added as a read-only screen for saved universes (no changes to the underlying Firestore schema or Security Rules).

## Technical requirements

| Requirement | Inspection / action |
|---|---|
| Flutter/Dart Android application | Source present; build release APK after `flutter clean` |
| MVVM from Lectures 10–11 | Dedicated ViewModel files now exist for Home, Solar, Planet, Builder, Universes, Auth/Profile, Missions, Leaderboard and Questions. Repository/data imports are inside ViewModels; check each UI path with Flutter tests |
| Course folders | `lib/ui/.../widgets`, `.../view_models`, `lib/data/repositories`, `lib/data/services`, `lib/domain/models`, `lib/routing` |
| No Firebase import under `lib/ui/` | Static scan passes; use `scripts/static_audit.py` |
| go_router | `lib/routing/router.dart`; includes new `/questions` route |
| Riverpod | Dedicated `Provider`/`Notifier`/`AsyncNotifier` view states; check Flutter analyzer |
| Firebase Authentication, Firestore, Security Rules | Existing project configured and tested earlier; modified rules have additional owner/data validation |
| Independently learned technology | Flame present in `pubspec.yaml`, `FlameGame` and active `GameWidget` |
| 3+ ViewModel or repository tests | Three existing Builder ViewModel tests previously passed; 5 additional Quiz tests are included but require local Flutter run |
| `AGENTS.md` at root | Included and updated |
| Pixel 9a emulator / physical Pixel phone | Earlier emulator functional tests; reinstall/test updated release APK |
| Private GitHub repo, correct name | `comp4768-project-pdhanaraj` created by user |
| GitHub collaborators | User previously confirmed instructor and TA access |
| Firebase Viewer permissions | Previously verified in Firebase Console screenshot |
| Follow Git rules | **Not fully met historically:** existing two commits were pushed to main. Continue with a truthful new feature branch and a reviewed pull request; do not invent earlier work |
| Node.js backend security | 13 pure Node tests pass in this container; expanded Firestore security tests require Emulator; npm dependency refresh required |

## Final deliverables and dates

**Code due Mon Dec. 7, 2026, 11:59 p.m. (Newfoundland):** `flutter clean`, ZIP the actual working project folder as the course requires (include actual `.git` history if requested by assignment Git workflow), run `flutter build apk --release`, test `build/app/outputs/flutter-apk/app-release.apk`, submit ZIP + APK + private repository URL. The supplied patched ZIP is **not** a compiled APK and intentionally does not include `.git` or generated build outputs.

**Video and AI reflection due Tue Dec. 8, 2026, 11:59 p.m.:** 10–15 minute unlisted video using your own voice, demonstrating every approved core and completed optional feature, Firestore console changes, View→ViewModel→Repository→Service code path, `flutter test` and a rejected Security Rule request. Submit the video URL and 1–3 page PDF reflection.

**AI reflection must be written by the student without AI writing or editing it.** Discuss actual harness/model, actual skills or MCP tools used, actual mistakes and corrections, and verify claims. Do not claim Codex CLI or MCP tools were used unless they really were.

Keep the Firebase project and Cloud Function operational until course marks are released. No grace days for this project.

## Priorities before submission

1. Apply patched source on a genuine new feature branch and review changes.
2. `flutter pub get`, `flutter analyze`, `flutter test` on Windows; fix any compilation problems.
3. `npm install` for current Firebase SDKs, `npm test`, `npm audit --omit=dev`, and Firestore Emulator rule tests.
4. Validate live services only after explicit redeployment and repeat sign-in, Builder CRUD, modes, mission reward and duplicate score test.
5. Build and test release APK, then prepare clean ZIP and PR.
6. Make video and write the reflection yourself.
