# Repository guidance

- Inspect relevant code, tests, and documentation before changing behavior.
- Keep changes focused, preserve existing validation and architectural boundaries,
  and add or update tests for behavioral changes.
- Use the skills in `.github/skills/` for Flutter/Dart development, Main Roads
  data, Tandem Drive networks, and routing architecture when applicable.
- Use the current stable Flutter SDK and its bundled Dart SDK, satisfying
  `pubspec.yaml` and the committed `pubspec.lock`. Keep the lockfile unchanged
  for infrastructure-only work; do not downgrade dependencies to fit an older SDK.
- For Flutter/Dart changes, use the real Flutter toolchain: run
  `flutter pub get`, `dart format --output=none --set-exit-if-changed .`,
  `flutter analyze`, and `flutter test`. Report exact failures and any checks
  that could not run. Do not substitute a temporary pure-Dart harness when
  Flutter is available.
- The Copilot setup-steps workflow prepares GitHub Actions-based coding-agent
  sessions after it is present on the default branch. Other environments,
  including cloud sandboxes, may not execute repository setup steps. Verify
  tool availability and clearly state when the active environment does not
  execute them; do not assume the workflow has run.
