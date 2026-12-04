# CosmoKids — security review (December 4, 2026)

This is a focused, best-effort **source audit**, not a formal penetration test or guarantee against all vulnerabilities. The teacher may use automated code-review agents. This document distinguishes mitigated issues from risks that still require setup, deployment, or testing.

## Changes included in this package

| Area | Finding and mitigation |
|---|---|
| Cloud Function input | Reject unknown fields, wrong types, oversized arrays, malformed question IDs and attempts to pass client-controlled points or another account's UID (`functions/input_validation.js`) |
| Trusted answer keys | Validate mission ID, mode and question ID against a **server-owned** bank; deep-freeze answer keys to prevent accidental in-process mutation |
| Duplicate awards | Existing Firestore transaction permits one score award per signed-in user, mission type and mode; separate client writes to `leaderboard` and `results` remain forbidden |
| Function resource consumption | Bound the `submitMission` callable with a maximum of 3 instances, concurrency 10, 20-second timeout, and 256 MiB memory. This limits some cost exposure but does not provide a per-account rate limit |
| Firestore profiles | Prohibit whitespace-only/leading/trailing whitespace nicknames; preserve immutable nickname and creation timestamp on update |
| Firestore universes | Add uniqueness checks for planet IDs in rules and Dart model validation; reject non-finite size/speed values client-side |
| Security tests | Expanded tests for cross-user reads/writes/deletes, spoofed profile changes, direct score writes, forged timestamps, invalid planets and duplicate planet IDs |
| Practice questions | Thirty locally stored AI-assisted questions are **unranked**; client-side answer keys cannot create trusted points, no AI API credentials in APK |
| Source ZIP | Excludes `.git`, `.dart_tool`, `build`, `node_modules`, debug logs, local Android settings, student proposal PDF, and service-account secrets |
| CI | GitHub Actions has `contents: read` only, plus Flutter and backend test jobs |

## Important remaining tasks (not fixed by source files alone)

**1. Firebase App Check — recommended hardening, currently NOT enforced.** `submitMission` requires Firebase Authentication, but an attacker with a valid account could invoke the callable outside the Android app. Configure Firebase App Check using Android Play Integrity for release and a registered debug token for your Pixel 9a emulator; monitor unverified call metrics; then enable `enforceAppCheck: true` on the callable and deploy. **Do not enable enforcement before client/App Check setup:** doing so could break the teacher's APK or emulator. Reference: https://firebase.google.com/docs/app-check/cloud-functions.

**2. Rate limiting and account abuse.** A malicious actor could create many accounts and send repeated calls even though each identity can only earn a bounded score. Instance/concurrency limits and your Cloud Run Functions spend cap reduce exposure, but don't eliminate denial-of-service or billing attacks. Consider identity verification, App Check, Cloud quotas, and per-user throttling if this app ever becomes public. Do not claim a CAPTCHA or age verification exists; the registration checkbox is a self-attestation.

**3. npm dependency advisories — requires network-connected refresh.** The uploaded code's `firebase-admin@13.10.0` tree had eight moderate vulnerabilities reported by `npm audit --omit=dev`. This package requests Admin `^14.5.1` and Functions `^7.4.0`. **The dependency upgrade has not been installed or runtime-tested here** because this environment cannot reach npm; the obsolete lockfile is intentionally omitted. Use `docs/DEPENDENCY_REFRESH.md`, regenerate and commit the lock, run `npm audit --omit=dev`, then test before deployment. Never use `npm audit fix --force` blindly.

**4. Rules testing and redeployment — required.** The uploaded repository previously passed five emulator rules tests and its previous rules were deployed. This audit expands the rules and test suite; **the changed rules must be tested against a local Firestore emulator and then deployed explicitly**. The ZIP does **not** update live Firebase services. From project root, with Java 21/Firebase CLI and Node 22:

```powershell
cd functions
npm install
cd ..
firebase emulators:exec --only firestore --project cosmokids-728e1 'node --test functions/firestore-rules-check.cjs'
```

Only if the tests pass, deploy intentionally:

```powershell
firebase deploy --only firestore:rules,functions:submitMission --project cosmokids-728e1
```

**5. Client Firebase config.** `android/app/google-services.json` and `lib/firebase_options.dart` contain public **client** configuration, not Admin SDK service-account private keys. Ensure the project ID remains `cosmokids-728e1`. Consider restricting enabled APIs appropriately in Google Cloud credentials and configure App Check. Never add server/API secrets to these files.

**6. Release signing.** `android/app/build.gradle.kts` uses debug signing for the release APK, as Flutter's test setup permits. It is not a production/Play Store signing setup. For this university evaluation, test whether the generated release APK installs and authenticates on both the TA's Pixel 9a emulator and a physical Pixel phone. A public app requires a securely stored release keystore and stronger operational controls.

**7. Firebase budget and uptime.** The user previously set a CA$5 alert and a CA$5 Cloud Run Functions service-level cap. Caps are not a blanket guarantee against charges. If the cap pauses the callable during marking, ranked scores will fail. Monitor billing and ensure Firebase remains active until grades are released.

**8. Local question bank.** The optional bank is AI-assisted authored but **offline**, not live-generated by OpenAI or Gemini. There is no live provider integration and no AI API bill. Treat it as practice and do not claim that the optional 'Ask Cosmo AI assistant' from the proposal is implemented.

## Security checks to demonstrate in video

- Owner can create a profile and save a valid universe; another account cannot read/edit/delete it.
- Invalid planet settings and forged update timestamps fail under Firestore Security Rules.
- A client cannot create or update `leaderboard/{uid}` or `users/{uid}/results/{id}`.
- Repeating the same correct mission does not award extra points.
- Confirm Firestore data belongs to the account's UID. Demonstrate using synthetic test accounts; do not show real passwords.

## Constraints on this audit

The audited archive was a Windows Flutter project with generated dependencies and build outputs. This environment has Node.js 22 and Python but lacks Flutter/Dart, Android SDK, Firebase CLI and an npm registry connection. Actual Flutter analysis/tests, emulator security tests and an Android release APK cannot be executed here; run the included `scripts/verify_cosmokids.ps1` on the development PC before marking the updates complete. Don't mistake this source audit for proof that a fully deployed release is vulnerability-free.
