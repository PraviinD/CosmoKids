# COMP 4768 CosmoKids — coding agent instructions

- Follow the **approved proposal** and `reference/DESIGN_SPEC.md` for approved scope and visual design.
- Flutter/Dart with course architecture: `lib/ui/<feature>/widgets` (Views), `lib/ui/<feature>/view_models` (Riverpod ViewModels), `lib/data/repositories`, `lib/data/services`, `lib/domain/models`, `lib/routing`.
- Views contain layout, gestures and navigation only; view models manage UI state/commands and call repositories. Never use BuildContext inside view models. Views must not call Firebase or repositories for app data directly.
- **No Firebase package imports under `lib/ui/`**. Firebase SDK calls belong in services. Repositories own data and convert raw service results to domain models. Do not let repositories call one another.
- go_router handles navigation; Riverpod handles shared state. Flame renders the animated custom universe.
- Enforce Firebase rules; never trust client-submitted scores. Only the deployed `submitMission` callable can award points. Use adult-managed accounts, nicknames only and no free-text chat for kids.
- Firebase client configuration created by FlutterFire (including its public API identifier) may be bundled; never embed service-account private keys, AI-provider secrets or admin credentials. Verify the Firebase project ID before deployment.
- Verify with `flutter analyze` and `flutter test` after each section. Check the Pixel 9a emulator and physical Android device.
- Keep design assets and research facts grounded; don't invent moon counts or claim orbits are scale accurate.
- Do not write the AI use reflection: course rules require the student to write that in their own words.

- The 30-item AI-assisted Discovery Questions bank is bundled offline for practice only; it does not grant ranked points. No on-device calls to paid AI APIs.
- Review `docs/REQUIREMENTS_AUDIT.md` and `docs/SECURITY_AUDIT.md` before final submission. Update the dependency lockfile using a network-connected Node.js 22 environment.
- Keep changes on genuine feature branches and open reviewed PRs. Do not rewrite or fabricate Git history.

- The Daily Space Discovery catalog is curated offline data. The Home ViewModel selects one object per local calendar day; route to `/discovery/:id`. Facts must be checked against the linked NASA pages, and art is illustrative.
