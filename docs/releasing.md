# Build and release Codlivo Snake

The continuous integration workflow checks formatting, analyzes Dart code, and runs automated tests. Version tags such as `v1.0.0` start the release workflow. It builds the native applications on Ubuntu and Windows, assembles the distribution files, and uploads them with a SHA-256 manifest. [CI workflow](../.github/workflows/ci.yml) · [Release workflow](../.github/workflows/release.yml)

## Published files

| Platform | Files |
| --- | --- |
| Ubuntu x86_64 | `codlivo-snake-linux-x64.tar.gz`, `codlivo-snake-linux-x64.deb` |
| Windows x86_64 | `codlivo-snake-windows-x64.zip`, `codlivo-snake-windows-x64-setup.exe` |
| Android ARM64 | `codlivo-snake-android-arm64.apk` with production signing, or `codlivo-snake-android-arm64-test-signed.apk` with the debug key |
| SHA-256 manifest | `SHA256SUMS.txt` |

Use Ubuntu 22.04 x86_64 or a compatible development environment for Linux distribution builds. The Linux release job uses Ubuntu 22.04 to keep its system-library baseline compatible with Ubuntu 22.04 and newer. The runtime depends on the libraries available to the system used for compilation. See the README for native build and packaging commands. [Build instructions](../README.md#develop)

## Android signing

Use a release keystore under your control and keep a secure, separately stored backup. Installations with different signing keys are incompatible for in-place upgrades.

For a local build, supply these values in the build process environment. `CODLIVO_ANDROID_KEYSTORE` must contain the absolute path to the keystore file. Use your shell or credential manager to load secret values outside the checkout.

- `CODLIVO_ANDROID_KEYSTORE`
- `CODLIVO_ANDROID_STORE_PASSWORD`
- `CODLIVO_ANDROID_KEY_ALIAS`
- `CODLIVO_ANDROID_KEY_PASSWORD`

For GitHub Actions, encode the binary keystore as a single-line Base64 value and set these repository secrets. The workflow decodes it into a temporary runner directory.

- `CODLIVO_ANDROID_KEYSTORE_BASE64`
- `CODLIVO_ANDROID_STORE_PASSWORD`
- `CODLIVO_ANDROID_KEY_ALIAS`
- `CODLIVO_ANDROID_KEY_PASSWORD`

Supply all four values for production signing. With all four absent, the build uses the Android debug signing key and the release workflow appends `-test-signed` to the APK filename. A partial configuration fails the Android build. Never commit the keystore, its Base64 representation, or passwords.

## Publish

Update the version in `pubspec.yaml` and `CHANGELOG.md`, commit the changes, and confirm that the CI checks passed. Create and push a version tag from the intended release commit.

```sh
git tag -a v1.0.0 -m "Codlivo Snake 1.0.0"
git push origin refs/tags/v1.0.0
```

Watch the release workflow and confirm the GitHub Release lists the expected files and manifest. Check that the production Android artifact has the expected certificate before distributing it. When building locally, add `--dart-define=CODLIVO_REPOSITORY_URL=<repository-url>` to `flutter build` using the current repository's absolute HTTPS URL. The hosted workflow sets the URL from GitHub's repository context.
