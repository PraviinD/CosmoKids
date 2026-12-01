# Suggested Git commit checkpoints

The ZIP contains the full source tree together, but you and the course TA can review it feature by feature. **Do not claim a section was tested until you have actually run it.** Use these commits in your local GitHub repo after each section is verified.

1. `chore: initialize Flutter project and course MVVM architecture` — pubspec, Android scaffold, AGENTS.md, router and providers.
2. `feat(ui): implement space theme and reusable planet graphics` — `lib/ui/core`, `reference/`.
3. `feat(explore): add animated solar-system explorer and planet details` — domain planet model, `lib/ui/explore`.
4. `feat(builder): add Flame universe creator, custom settings and save flow` — game, universe models, builder, universes list, repositories.
5. `feat(auth): add adult Firebase accounts and profile modes` — auth/profile screen, repositories, Firebase config locally.
6. `feat(missions): add challenges and server-verified ranking` — mission UI, Cloud Functions, leaderboard, rules.
7. `test: add Dart and backend checks; prepare Android release` — tests, fixes, Firebase deployment configuration, documentation.

For each commit, run `flutter analyze`, `flutter test` (and `npm test` for backend changes), inspect `git diff`, stage the files and commit. Then push to your private `comp4768-project-pdhanaraj` repository. Keep Firebase project active until grades are released.

Never commit untracked credentials or fabricate intermediate history. Start with a genuine initial commit of the files you tested, then use additional commits for fixes and refinements.
