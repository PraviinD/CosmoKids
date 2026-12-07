# CosmoKids — December 6 client-only fixes: apply & verify

## Changes

- Daily Space Discovery: 35 NASA-linked curated entries, new route `/discovery/:id`, separate Junior/Explorer descriptions, responsive home card; the selected object changes by local calendar day.
- Firebase: distinct Auth, Firestore and Callable Function services; repositories own app data; Firebase SDK packages are imported only in `lib/data/services/` and `main.dart` initialization.
- Missions: the selected question, answer, order, score submission/status and mode now belong to `MissionsViewModel`; view only handles layout/dragging. The default mode follows the signed-in profile.
- Learning mode selection on planet/discovery/mission pages persists via `ProfileViewModel` for a signed-in user.
- Existing scoring backend, Firestore Security Rules, Firebase configuration, Flame builder, all six core features and cloud project remain untouched.

## Apply safely on your Windows Git repository

**These are PowerShell commands, run from the real local `comp4768-project-pdhanaraj-git` repository.**

1. Save a backup of the previously working release APK somewhere outside the `build` folder:

```powershell
Copy-Item .\build\app\outputs\flutter-apk\app-release.apk ..\CosmoKids_PreFix_Release_Backup.apk
```

2. Switch to the already-created fixes branch (not `main`):

```powershell
git switch fix/firebase-service-layer
git status --short
```

3. Put `CosmoKids_Fix_Patch.zip` into the parent `V2` folder and unpack it over the repository (the ZIP contains **only modified/new tracked-source paths**, never `.git` or generated folders):

```powershell
Expand-Archive -Path "..\CosmoKids_Fix_Patch.zip" -DestinationPath "." -Force
git status --short
```

4. Test before committing. If there are errors, **do not merge or replace the working main APK**:

```powershell
flutter pub get
flutter analyze
flutter test
python scripts/static_audit.py
Push-Location functions
npm test
Pop-Location
flutter build apk --release
```

5. Install the newly rebuilt APK on the emulator and smoke-test both modes, daily discovery and details, login, five-planet save/reopen, all three missions, duplicate reward prevention and leaderboard. Verify that the connected device is the intended Pixel 9a Android emulator.

6. After all checks are green, `git add`, commit **your actual changes**, push this branch, open a reviewed pull request and merge to `main`. Build the final APK from updated main and submit according to `Course Project.pdf`. Don't use this patch ZIP as your final Brightspace submission.

## Constraints

- **No backend redeployment is required** by this patch; it changes Dart client code only. The original live Firestore Rules and callable remain in place.
- Do not claim an app has passed Flutter tests or a release build until you've actually run them.
- Your December 7 code ZIP and APK and December 8 video plus personally written AI reflection have separate deadlines. The reflection cannot be authored or edited by AI.
