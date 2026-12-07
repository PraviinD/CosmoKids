> This file is a historical December 4 report. For the new December 6 client changes, see `docs/APPLY_DEC6_FIX.md` and `docs/DAILY_DISCOVERY.md`. Old "requires Windows" sections refer to the prior patch.

# Automated tests actually run here — December 4, 2026

**Environment:** Node.js 22.16.0, Python 3, Java 21. Flutter SDK, Dart SDK, Firebase CLI, Android SDK and npm registry connectivity are unavailable in this environment.

## Passed

| Check | Result |
|---|---|
| `node --test functions/*.test.js` | **13 passed, 0 failed** (8 original mission logic, 1 immutable-answer test, 4 input validation tests) |
| `node --check` on backend JS files | Passed syntax checks |
| `python scripts/static_audit.py` | **0 failing checks** (30 distinct questions, stage order, no Firebase imports in `lib/ui`, local import targets, source hygiene, ViewModel folder coverage) |
| JSON/YAML and configuration parsing | Passed syntactic validation of bundled config files |

## Requires your Windows environment before submission

- `flutter pub get`, `flutter analyze`, `flutter test` (12 tests had passed on the earlier pre-patch source, **not** on this version; this patch also adds five Flutter tests).
- `npm install` and `npm audit --omit=dev` (the source requests Admin 14/Functions 7; the lockfile must be regenerated).
- `firebase emulators:exec ...` for the **expanded** Firestore rules tests (previous five tests passing do not prove the changed rules work).
- Android emulator installation and release APK build.
- Live Firebase deployment and retest of changed Cloud Function and rules, only after local checks pass.

### What was not claimed

No assertion that the modified app has passed `flutter analyze`, an Android release build, all Firestore emulator tests, a live pen test, or that it is free of all vulnerabilities. Do not equate Node syntax testing with a live Cloud Function run.
