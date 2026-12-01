---
name: flutter-dart-development
description: Develop, review, format, analyze, and test Flutter or Dart changes in this repository.
---

# Flutter/Dart development

- Inspect the affected architecture and tests before editing. Keep changes focused
  and add or update tests for behavioral changes.
- Resolve dependencies with `flutter pub get`. For implementation tasks, format
  changed Dart files. Check formatting without modifying files using
  `dart format --output=none --set-exit-if-changed lib test` (the CI scope);
  include other affected Dart paths as appropriate. Keep reviews read-only.
- Run `flutter analyze`, targeted `flutter test <path>` tests, then `flutter test`
  for the full suite. Investigate failures rather than weakening tests or
  validation; report any checks that could not be run.
- Review the final diff for unintended changes. See `README.md` and
  `.github/workflows/flutter-ci.yml` for repository development and CI commands.
