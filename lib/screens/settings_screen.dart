import 'dart:async';

import 'package:flutter/material.dart';

import '../localization/app_localizations.dart';
import '../services/platform_services.dart';
import '../services/preferences.dart';
import '../widgets/secondary_page.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.preferences,
    required this.platform,
  });

  final PreferencesController preferences;
  final PlatformServices platform;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: preferences,
      builder: (context, child) {
        return SecondaryPage(
          title: strings.text('settings'),
          children: [
            ListTile(
              title: Text(strings.text('language')),
              leading: const Icon(Icons.language_rounded),
              trailing: DropdownButtonHideUnderline(
                child: DropdownButton<AppLanguage>(
                  key: const ValueKey('language-choice'),
                  value: preferences.language,
                  items: [
                    for (final language in AppLanguage.values)
                      DropdownMenuItem(
                        value: language,
                        child: Text(strings.text(language.name)),
                      ),
                  ],
                  onChanged: (language) {
                    if (language != null) {
                      unawaited(preferences.setLanguage(language));
                    }
                  },
                ),
              ),
            ),
            SwitchListTile(
              key: const ValueKey('sound-switch'),
              title: Text(strings.text('sound')),
              secondary: const Icon(Icons.volume_up_outlined),
              value: preferences.soundEnabled,
              onChanged: (value) =>
                  unawaited(preferences.setSoundEnabled(value)),
            ),
            SwitchListTile(
              key: const ValueKey('haptics-switch'),
              title: Text(strings.text('haptics')),
              secondary: const Icon(Icons.vibration_rounded),
              value: preferences.hapticsEnabled,
              onChanged: (value) =>
                  unawaited(preferences.setHapticsEnabled(value)),
            ),
            SwitchListTile(
              key: const ValueKey('controls-switch'),
              title: Text(strings.text('directionButtons')),
              secondary: const Icon(Icons.gamepad_outlined),
              value: preferences.directionButtonsEnabled,
              onChanged: (value) =>
                  unawaited(preferences.setDirectionButtonsEnabled(value)),
            ),
            ListTile(
              leading: const Icon(Icons.fullscreen_rounded),
              title: Text(strings.text('fullscreen')),
              onTap: () => unawaited(platform.toggleFullscreen()),
            ),
          ],
        );
      },
    );
  }
}
