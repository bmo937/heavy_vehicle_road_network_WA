---
name: flutter-dart-development
description: Develop, review, format, analyze, and test Flutter or Dart changes in this repository.
---

# Flutter/Dart development

- Inspect the affected architecture and tests before editing.
- Use the current stable Flutter SDK with its bundled Dart SDK, satisfying
  `pubspec.yaml` and the committed `pubspec.lock`. Preserve the lockfile for
  infrastructure-only changes rather than downgrading dependencies for an older SDK.
- Resolve dependencies with `flutter pub get`. For implementation tasks, format
  changed Dart files. Check formatting without modifying files using
  `dart format --output=none --set-exit-if-changed .`. Keep reviews read-only.
- Run `flutter analyze`, targeted `flutter test <path>` tests, then `flutter test`
  for the full suite using the real Flutter toolchain, not a temporary pure-Dart
  harness when Flutter is available. Investigate and report exact failures and
  any checks that could not be run rather than weakening tests or validation.
- To run Flutter analysis and tests for a pushed implementation branch when
  local Flutter is missing and dispatch is authorized, run
  `gh workflow run flutter-ci.yml --ref <branch>`, inspect that run's logs, and
  report unrun checks.
- Review the final diff for unintended changes. See `README.md` and
  `.github/workflows/flutter-ci.yml` for repository development and CI commands.
