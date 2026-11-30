# Boneloader

A native mod.io mod downloader for BONELAB, built in Flutter for Linux and Windows.

- Refactor rather than duplicating code.
- Goal is an A+ codebase.
- Keep 100% test coverage; run `flutter test --coverage` and check `coverage/lcov.info`.
- Every screen needs a golden test; run `flutter test --update-goldens` after UI changes.
- No hardcoded user-facing strings; everything goes through the ARB files in `lib/l10n`.
- Desktop builds use a hidden native title bar; the custom top bar lives in `lib/views/shell/`.
- Mod.io API access goes through `lib/services/modio_api.dart`; never commit user tokens.
- Use conventional commits so cocogitto can bump versions.
