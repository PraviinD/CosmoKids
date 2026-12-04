# Apply the reviewed CosmoKids changes to your existing GitHub repository

This ZIP was created from the source snapshot you uploaded on December 4. It is **not** a new Git commit, and it does not push or deploy anything.

1. In your **existing Windows repository**, save/backup the current work and confirm `git status` is clean. If you have local uncommitted changes, commit them truthfully or back them up before copying files.
2. In PowerShell from the existing project root:

```powershell
git switch main
git pull --ff-only origin main
git switch -c feature/mvvm-security-discovery-questions
```

3. Copy the **contents** of the archive’s top-level project folder from the supplied patch ZIP into the **root** of your existing repository, allowing source files to overwrite when prompted. Don't copy another `.git` folder. If applying the changed-files ZIP, it contains only added/modified paths, not generated build artefacts.
4. Delete the obsolete `functions/package-lock.json` **if still present**, then from project root run `cd functions; npm install; npm test; npm audit --omit=dev; cd ..` to regenerate the dependency lock using your internet connection. Stop and review any peer errors or security advisories before deploying.
5. Run `flutter pub get`, `flutter analyze`, `flutter test`, and the Firestore Emulator rules tests. The helper `scripts/verify_cosmokids.ps1` performs these checks. Check the app on the Pixel 9a emulator. Do **not** deploy or push if checks fail.
6. Examine `git diff` for inadvertent credentials, `.gitignore` issues, and scope. Create one or more **real** descriptive commits for changes you reviewed and tested:

```powershell
git status
git diff --check
git add lib assets/data scripts docs test firestore.rules functions pubspec.yaml .github/workflows/ci.yml AGENTS.md README.md PROJECT_STATUS.md
git diff --cached --check
git commit -m "Improve MVVM structure and add adaptive Solar System practice"
git push -u origin feature/mvvm-security-discovery-questions
```

7. On GitHub, open a pull request into `main`, review it, and merge it according to the course workflow. Keep the feature branch; never fake earlier commits to meet a count.
8. After emulator tests, intentionally deploy `firestore.rules` and `submitMission` to `cosmokids-728e1` and retest real Firebase scoring. This source ZIP does not deploy backend changes.
9. Build the release APK and prepare the official Brightspace submission ZIP yourself from your working repository after `flutter clean`. The course's own ZIP instructions control the final submission, not the size of this patch.

`android/app/google-services.json` belongs to your Firebase app and was already part of your original source snapshot. The patch ZIP does not alter that file. It is client configuration, not a privileged service-account key.

**Do not use `git add .` blindly.** Check whether local secrets, debug logs, and generated files are ignored. The course project has no grace days.
