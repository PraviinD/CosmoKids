# CosmoKids — Explore, Build & Discover Space

COMP 4768 (Fall 2026) • Project owner: **Praveen Dhanaraj** • MUN **pdhanaraj**

A Flutter/Android astronomy app based on the approved three-page proposal and the supplied eight-screen design handoff. The app includes an animated real Solar System, Junior/Explorer planet facts, a Flame-powered fictional universe builder, Firebase accounts, saved universes, three interactive missions and **server-verified** leaderboard scores.

## What is included

| Feature | Source / status |
|---|---|
| Home, Solar System, Planet Details | Flutter UI and bundled astronomy data |
| Eight designed screens | Flutter UI, custom planet painter, galaxy palette |
| Solar System motion | Flutter animation; deliberately not to astronomical scale |
| Fictional universe animation | Flame `UniverseGame` (Play/Pause, size/color/orbit settings) |
| Save/edit/delete universes | Firestore repository; requires Firebase project |
| Adult email/password sign-in | Firebase Auth; requires Firebase project |
| Three interactive missions | Planet order, planet match, orbital destination; Junior/Explorer |
| Ranked points | Cloud Function validates answers, awards once per mission/level |
| Firestore security | `firestore.rules` (no client score writes, owner-only universes) |
| Tests | Dart unit tests and pure Node mission-logic tests |

The approved proposal's **optional** Ask Cosmo/OpenAI assistant and Universe Passport are **not included**. Avoid claiming those optional features in the demonstration. The app does not collect children's real names; adult accounts manage learner profiles. The Solar System facts are offline; the ranked leaderboard requires connection.

## Important: environment-dependent setup

The files in this archive are **source code, not a prebuilt APK**. The creation environment did **not** contain a Flutter or Android SDK, so it could not run `flutter analyze`, `flutter test`, or `flutter build apk`. Those steps must be carried out on your development machine. The bundled Android folder is adapted from the course starter; Flutter may need to regenerate its Gradle wrapper files.

1. Install Flutter and Android Studio/SDK. Verify `flutter doctor`.
2. Open this folder in VS Code or Android Studio.
3. Run **`flutter create --platforms android --project-name cosmokids --org ca.mun.comp4768 .`** once to restore any missing Flutter-generated Gradle wrapper files. It can safely be run on this existing project; examine the git diff for any overwritten native config.
4. Run `flutter pub get`, then `flutter analyze` and `flutter test`.
5. Configure your own Firebase project as below.
6. Run on Pixel 9a using `flutter run`. Verify the builder animation, planet tapping, missions, sign-in, save/load and leaderboard.
7. Run `flutter build apk --release` and check `build/app/outputs/flutter-apk/app-release.apk`.

Do **not** upload Firebase service-account JSON, secrets or OpenAI API keys to GitHub. You should never need to paste any secrets into the chat.

## Firebase setup (requires action in your own Google account)

1. Create a Firebase project. Add an Android app with package **`ca.mun.comp4768.cosmokids`**.
2. Enable **Authentication → Sign-in method → Email/Password**.
3. Create **Cloud Firestore** in production mode; do not leave permissive test rules active.
4. Install Firebase CLI and FlutterFire CLI, then sign in to your account: `firebase login`, `dart pub global activate flutterfire_cli`.
5. From this Flutter project folder run `flutterfire configure --platforms=android` and select the Firebase project. This **replaces `lib/firebase_options.dart`**, which currently contains a compile-safe placeholder. FlutterFire configures Android Gradle integration too.
6. Create/choose a Firebase project alias: `firebase use --add` (or `firebase use PROJECT_ID`).
7. The verified leaderboard uses **Cloud Functions for Firebase**, which generally requires the Blaze billing plan. Set a billing alert and understand charges before enabling it.
8. Run `cd functions && npm install && npm test && cd ..`, then `firebase deploy --only firestore:rules,functions`.
9. Open the application and create an adult-managed account with a non-identifying nickname. Play a mission and confirm in Firestore that `users/{uid}/results` and `leaderboard/{uid}` were created by the function. Try to edit a score document directly from the client; security rules must reject the write.

If you haven't configured Firebase yet, **visitor mode still provides offline planet exploration, the unsaved universe builder and practice missions**. Saving, accounts and ranked scoring require the cloud services.

### Security rule demonstration

- User A may save only under `users/A/universes/...`.
- User B cannot read, edit or delete A's universes.
- Clients cannot write to `leaderboard` or `users/{uid}/results`.
- Functions use the Admin SDK to write verified results; scoring each mission/level twice awards no additional points.

## Test commands

```sh
flutter pub get
flutter analyze
flutter test
cd functions && npm install && npm test
```

## Code architecture

- `lib/ui/<feature>/widgets`: Screens, gestures, animations and navigation only
- `lib/ui/<feature>/view_models`: Riverpod commands and UI state
- `lib/data/repositories`: Firebase integration and Firestore CRUD
- `lib/data/services`: Bundled astronomy facts
- `lib/domain/models`: Planet, universe, mission and score objects
- `lib/game`: Flame canvas, moving planets, orbit painter
- `lib/routing`: go_router and five-tab navigation

The app intentionally has **no Firebase imports under `lib/ui/`**, following the instructor's constraints. See `AGENTS.md`, `docs/commit_plan.md` and the actual course proposal in `reference/`.

## What to show in the final video

Demonstrate every core feature, live Firestore changes, a rejected Firestore write, the MVVM call chain, Flame animation, `flutter test` results and the APK on the Pixel emulator. The AI reflection must be written by the student in their own words, without AI writing or editing, as the course requires.
