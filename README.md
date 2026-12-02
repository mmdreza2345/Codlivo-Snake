# Codlivo Snake

[فارسی](README.fa.md) · [Downloads](../../releases) · [Apache License 2.0](LICENSE)

Codlivo Snake is a lightweight, fully offline game for Ubuntu, Windows, and Android. Its dotted board, circular electric-blue snake, and minimal interface are designed for keyboard and touch play. Developed under the CODLIVO brand.

## Screenshots

![Codlivo Snake main menu on Linux](docs/screenshots/menu.png)

![Codlivo Snake gameplay on Linux](docs/screenshots/game.png)

## Play

- **Classic** ends the run when you hit a wall. **Endless** wraps the board at the edges. Colliding with the snake’s body ends the run in either mode.
- Choose Easy, Normal, or Hard. Each food is worth 10 points and speeds up the snake. Fill every cell to win.
- Scores and preferences stay on your device. Includes English and Persian with right-to-left layouts, optional sound and haptics, and a touchscreen directional pad.

### Controls

| Action | Ubuntu and Windows | Android |
| --- | --- | --- |
| Move | Arrow keys or WASD | Swipe or use the optional directional buttons |
| Pause or resume | Space | Pause or resume button |
| Restart | R or the restart button | Restart button |
| Go back | Escape on pause and result screens | System back or the back button |
| Fullscreen | F11 or Fullscreen in Settings | Fullscreen in Settings |

Escape pauses an active game. Android pauses the game when the app goes into the background.

## Install

Download the package for your platform and `SHA256SUMS.txt` from the same GitHub Release. The desktop packages support x86_64. The Android package targets ARM64. [GitHub Releases](../../releases)

### Ubuntu

Install the Debian package and launch the game from the application menu or from a terminal.

```sh
sudo apt install ./codlivo-snake-linux-x64.deb
codlivo-snake
```

For portable use, extract the entire archive and start the executable in its extracted directory. The archive contains the Flutter runtime and app data. Ubuntu supplies GTK and the other system libraries.

```sh
tar -xzf codlivo-snake-linux-x64.tar.gz
./codlivo-snake/codlivo-snake
```

For a per-user application menu entry, run `./codlivo-snake/install.sh` after extraction.

On Ubuntu, verify the selected download against the manifest with `sha256sum --ignore-missing -c SHA256SUMS.txt`.

### Windows

Run `codlivo-snake-windows-x64-setup.exe` and follow the installer. It installs for the current user. Use **Settings → Apps → Installed apps** to uninstall.

For portable use, extract the complete ZIP and run the executable from the extracted directory.

```powershell
Expand-Archive .\codlivo-snake-windows-x64.zip .\codlivo-snake
.\codlivo-snake\codlivo-snake.exe
```

On Windows, compare `Get-FileHash .\codlivo-snake-windows-x64.zip -Algorithm SHA256` with the ZIP entry in the manifest.

### Android

On an ARM64 device, open `codlivo-snake-android-arm64.apk` to install it. Android may ask you to allow installation from the app that opened the download. You can also connect a physical device with USB debugging enabled and install from a computer with Android Platform Tools.

```sh
adb install ./codlivo-snake-android-arm64.apk
```

A package named `codlivo-snake-android-arm64-test-signed.apk` is signed with a debug key for testing. Android requires a matching signing key for in-place upgrades. Switching signing keys normally requires uninstalling the existing app, which deletes its saved data.

## Develop

Clone this repository using GitHub's **Code** menu, enter the checkout, and install Flutter 3.44.0, the SDK version pinned in GitHub Actions. It includes Dart 3.12. The first dependency resolution downloads the Dart packages and platform tools. [Flutter installation](https://docs.flutter.dev/get-started/install) · [CI configuration](.github/workflows/ci.yml)

```sh
flutter doctor -v
flutter pub get
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
```

### Ubuntu desktop

Install the Ubuntu desktop build prerequisites.

```sh
sudo apt update
sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev libstdc++-12-dev
flutter run -d linux
```

For a low-memory computer, close other development tools during builds and use a restricted Ninja build if the default native build runs out of memory. On a connection that restricts package downloads, populate Flutter's platform cache and the Pub and Ubuntu package caches using an approved connected machine or mirror. Run `flutter pub get --offline` when the entire Pub cache is available. Turn off additional dependency resolution with `--no-pub` after dependencies are ready.

```sh
flutter precache --linux
flutter build linux --release --no-pub
./scripts/package-linux.sh build/linux/x64/release/bundle dist
```

If native compilation is interrupted by memory pressure after CMake configuration, run `ninja -j2 -C build/linux/x64/release install` to finish the existing build with two jobs.

### Windows desktop

Use Windows with Visual Studio and the **Desktop development with C++** workload. Install Inno Setup 6.3 or newer to produce the installer. Use PowerShell from the checkout.

```powershell
flutter run -d windows
flutter build windows --release
.\scripts\package-windows.ps1 -BundleDirectory build\windows\x64\runner\Release -OutputDirectory dist
```

### Android

Install the Android SDK, Android Platform Tools, and JDK 17. Run `flutter doctor --android-licenses` and review any outstanding setup reported by `flutter doctor -v`. A physical device with USB debugging avoids the memory and storage costs of an emulator.

```sh
flutter devices
flutter run
flutter build apk --release --split-per-abi --target-platform android-arm64
```

Flutter writes the ARM64 APK to `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`. Configure all four signing variables for a production-signed build. [Release instructions](docs/releasing.md)

## Project layout

| Location | Purpose |
| --- | --- |
| `lib/game/engine/`, `lib/game/models/` | Grid simulation, rules, and game state |
| `lib/game/input/`, `lib/game/rendering/` | Input handling and board rendering |
| `lib/app/`, `lib/screens/`, `lib/widgets/` | Flutter application and interface |
| `lib/services/`, `lib/localization/` | Local settings, platform integration, and translations |
| `android/`, `linux/`, `windows/` | Native runners |
| `test/`, `integration_test/` | Automated tests |
| `scripts/`, `.github/workflows/` | Native packaging and release automation |

## Contribute

Open an issue to discuss substantial changes. Follow the development checks before opening a pull request. [Contribution guide](CONTRIBUTING.md) · [Code of conduct](CODE_OF_CONDUCT.md) · [Security reporting](SECURITY.md) · [Privacy](PRIVACY.md)

## License and attribution

Copyright 2026 CODLIVO. The Apache License 2.0 permits commercial use, modification, and redistribution subject to its terms. Section 6 limits use of the CODLIVO names and trademarks to purposes such as describing the origin of the work and reproducing the NOTICE. [License](LICENSE) · [NOTICE](NOTICE) · [Third-party notices](docs/third-party.md)

Made with passion by CODLIVO.
