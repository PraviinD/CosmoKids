# Dependency update required before redeploying Firebase Functions

The uploaded source contained `firebase-admin@13.10.0`, `firebase-functions@6.6.0`, and a lockfile with npm advisory-affected transitive dependencies. `firebase-functions@6.6.0` also declares a peer dependency that does **not** include `firebase-admin@14`.

The audited source now requests compatible modern major lines:

- `firebase-admin@^14.5.1` (contains a November 2026 fix for prototype pollution in its internal `deepExtend` utility)
- `firebase-functions@^7.4.0` (use this newer functions SDK alongside Admin 14)

**This environment cannot access npm's package registry.** Therefore, it cannot resolve or test the upgraded dependency tree. To avoid distributing an inconsistent or vulnerable lockfile, the outdated `functions/package-lock.json` was intentionally omitted.

On your Windows development computer, **before deploying the modified backend**, run:

```powershell
cd functions
npm install
npm ls firebase-admin firebase-functions
npm test
npm audit --omit=dev
cd ..
```

Verify that these commands succeed and that `npm audit --omit=dev` does not report unresolved production advisories. Commit the newly generated `functions/package-lock.json` on your feature branch.

Only then use your own Firebase CLI to deploy `submitMission` to your verified project. The hosted function running now remains unchanged until you deploy it. Never upload npm credentials, API secrets, private keys, or a service-account JSON file.

For broader validation, run `scripts/verify_cosmokids.ps1` from the project root (requires Flutter, Java, Node, Firebase CLI and internet access). It runs Flutter analyze/tests, Node tests and Emulator rules tests but does NOT deploy.
