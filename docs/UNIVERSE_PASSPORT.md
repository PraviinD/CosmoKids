# Universe Passport (optional COMP 4768 feature)

This add-on is based on the existing CosmoKids saved-universe model and does not change
Cloud Firestore data, Firebase Security Rules, authentication or mission scoring.

## What it adds

- A **View Passport** button for each saved universe under **Profile → My Universes**.
- A read-only passport showing the universe title, its star (Sun), last updated date,
  number of planets, and each custom planet's name, colour, relative size and orbit setting.
- A dedicated go_router route (`/passport/:id`) and a Riverpod ViewModel.
- Unit tests for the passport's display-data conversion.

The star is always **Sun**, consistent with the existing `Universe.toMap()` data format.
This is an illustrated souvenir of a fictional system, not a physics simulation.

## Apply this patch

Extract the patch ZIP into the **CosmoKids project root** (the directory with `pubspec.yaml`).
Back up your previous working APK/source first. This add-on changes only files listed in
this patch; do not overwrite `firestore.rules` or files in `functions/`.

Example PowerShell commands (place the ZIP in the `V3` directory):

```powershell
cd "D:\MEMORIAL\COMP 4768\Project\V3\CosmoKids"
git switch main
git status --short
git switch -c feature/universe-passport
Expand-Archive -LiteralPath "..\CosmoKids_Universe_Passport_Patch.zip" -DestinationPath . -Force
flutter pub get
flutter analyze
flutter test
```

Then start your Android emulator and test:

1. Sign in using an adult test account.
2. Open **Profile → My Universes** and select **View Passport** on a saved universe.
3. Confirm the universe name, Sun and planet list match that saved universe.
4. Open another saved universe, go back, sign out, and confirm the passport requires login.
5. Check that creating, editing and deleting universes and server-side scoring still work.

Only after all checks pass, commit the patch, push a branch, and merge a PR if GitHub
Actions is green. Rebuild a release APK and test it independently on Android.

**IMPORTANT:** If the code or APK has already been submitted to Brightspace, this is a
new version. You must regenerate the final source ZIP, keep the non-Git-tracked Android
Gradle wrapper files, include the private `test_accounts.txt`, replace the release APK,
and resubmit the complete package before the deadline. Keep passwords out of Git.

Do not describe this optional feature as implemented in the submitted version unless
it has actually been built, tested, merged and resubmitted.
