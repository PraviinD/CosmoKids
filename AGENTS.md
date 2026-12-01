# COMP 4768 CosmoKids — coding agent instructions

- Follow the **approved proposal** and `reference/DESIGN_SPEC.md` for approved scope and visual design.
- Flutter/Dart with course architecture: `lib/ui/<feature>/widgets` (Views), `lib/ui/<feature>/view_models` (Riverpod ViewModels), `lib/data/repositories`, `lib/data/services`, `lib/domain/models`, `lib/routing`.
- Views contain layout, gestures and navigation only; view models manage UI state/commands and call repositories. Never use BuildContext inside view models. Views must not call Firebase or repositories for app data directly.
- **No Firebase package imports under `lib/ui/`**. Firebase operations belong in repositories. Services are appropriate for independent data sources.
- go_router handles navigation; Riverpod handles shared state. Flame renders the animated custom universe.
- Enforce Firebase rules; never trust client-submitted scores. Only the deployed `submitMission` callable can award points. Use adult-managed accounts, nicknames only and no free-text chat for kids.
- No hardcoded Firebase or OpenAI API keys. Run `flutterfire configure` on the developer's machine.
- Verify with `flutter analyze` and `flutter test` after each section. Check the Pixel 9a emulator and physical Android device.
- Keep design assets and research facts grounded; don't invent moon counts or claim orbits are scale accurate.
- Do not write the AI use reflection: course rules require the student to write that in their own words.
