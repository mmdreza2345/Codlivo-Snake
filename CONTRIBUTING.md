# Contributing to Codlivo Snake

Discuss significant gameplay, compatibility, and interface changes in an issue before opening a pull request. For bugs, share the app version, platform, mode, difficulty, and steps to reproduce. Use private reporting for security issues. [Open issues](../../issues) · [Security reporting](SECURITY.md)

1. Fork the repository and branch from `main`.
2. Install the Flutter version pinned in CI and run `flutter pub get`. [Development setup](README.md#develop)
3. Keep gameplay rules in the pure Dart engine. Update translations together and keep saves compatible with existing versions.
4. Add coverage for the behavior you change. For rendering or control changes, test keyboard and touch routes where practical and check the Persian layout in addition to English.
5. Run these checks before opening a pull request.

   ```sh
   dart format lib test integration_test
   flutter analyze
   flutter test
   ```

6. Describe the change and verification in the pull request. Include an updated screenshot if the interface changes.

Keep platform builds reproducible, and keep signing keys and generated artifacts out of source control. New dependencies need a clear purpose, a compatible license, and documented attribution. Contributions are licensed under Apache 2.0 per Section 5 unless explicitly stated otherwise. [License](LICENSE) · [Third-party dependencies](docs/third-party.md)
