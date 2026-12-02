import 'dart:async';

import 'package:flutter/material.dart';

import '../app/snake_theme.dart';
import '../game/engine/snake_engine.dart';
import '../localization/app_localizations.dart';
import '../services/platform_services.dart';
import '../services/preferences.dart';
import '../widgets/menu_artwork.dart';
import '../widgets/snake_chrome.dart';
import 'about_screen.dart';
import 'game_screen.dart';
import 'settings_screen.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({
    super.key,
    required this.preferences,
    required this.platform,
  });

  final PreferencesController preferences;
  final PlatformServices platform;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, size) {
            final wide = size.maxWidth >= 760;
            final showMobileArtwork = !wide && size.maxHeight >= 690;
            final padding = wide ? 40.0 : 24.0;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: padding, vertical: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: size.maxHeight - 40),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: wide ? 920 : 440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: BrandLockup(),
                        ),
                        const SizedBox(height: 25),
                        if (wide)
                          Row(
                            children: [
                              Expanded(
                                flex: 42,
                                child: _MenuControls(
                                  preferences: preferences,
                                  platform: platform,
                                  strings: strings,
                                ),
                              ),
                              const SizedBox(width: 64),
                              const Expanded(flex: 52, child: MenuArtwork()),
                            ],
                          )
                        else ...[
                          if (showMobileArtwork)
                            const Center(
                              child: SizedBox(width: 184, child: MenuArtwork()),
                            ),
                          _MenuControls(
                            preferences: preferences,
                            platform: platform,
                            strings: strings,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MenuControls extends StatelessWidget {
  const _MenuControls({
    required this.preferences,
    required this.platform,
    required this.strings,
  });

  final PreferencesController preferences;
  final PlatformServices platform;
  final AppLocalizations strings;

  void _open(BuildContext context, Widget page) {
    unawaited(
      Navigator.of(
        context,
      ).push<void>(MaterialPageRoute<void>(builder: (context) => page)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            strings.text('title'),
            style: const TextStyle(
              fontSize: 74,
              fontWeight: FontWeight.w800,
              height: 1.14,
            ),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          key: const ValueKey('play-button'),
          onPressed: () => _open(
            context,
            GameScreen(preferences: preferences, platform: platform),
          ),
          child: Text(strings.text('play')),
        ),
        const SizedBox(height: 25),
        _Choices<GameMode>(
          label: strings.text('mode'),
          keyPrefix: 'mode',
          values: GameMode.values,
          selected: preferences.mode,
          labelFor: (mode) => strings.text(mode.name),
          onSelected: (mode) => unawaited(preferences.setMode(mode)),
        ),
        const SizedBox(height: 15),
        _Choices<Difficulty>(
          label: strings.text('difficulty'),
          keyPrefix: 'difficulty',
          values: Difficulty.values,
          selected: preferences.difficulty,
          labelFor: (difficulty) => strings.text(difficulty.name),
          onSelected: (difficulty) =>
              unawaited(preferences.setDifficulty(difficulty)),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              key: const ValueKey('settings-button'),
              onPressed: () => _open(
                context,
                SettingsScreen(preferences: preferences, platform: platform),
              ),
              icon: const Icon(Icons.settings_outlined, size: 18),
              label: Text(strings.text('settings')),
            ),
            TextButton.icon(
              key: const ValueKey('about-button'),
              onPressed: () => _open(context, AboutScreen(platform: platform)),
              icon: const Icon(Icons.info_outline_rounded, size: 18),
              label: Text(strings.text('about')),
            ),
          ],
        ),
      ],
    );
  }
}

class _Choices<T extends Enum> extends StatelessWidget {
  const _Choices({
    required this.label,
    required this.keyPrefix,
    required this.values,
    required this.selected,
    required this.labelFor,
    required this.onSelected,
  });

  final String label;
  final String keyPrefix;
  final List<T> values;
  final T selected;
  final String Function(T value) labelFor;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: Text(
            label,
            style: const TextStyle(
              color: snakeMuted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: snakeSurface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              for (final value in values)
                Expanded(
                  child: Semantics(
                    selected: value == selected,
                    child: TextButton(
                      key: ValueKey('$keyPrefix-${value.name}'),
                      style: TextButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                        backgroundColor: value == selected
                            ? const Color(0xff202d4d)
                            : Colors.transparent,
                        foregroundColor: value == selected
                            ? const Color(0xffb7cbff)
                            : snakeMuted,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 8,
                        ),
                      ),
                      onPressed: () => onSelected(value),
                      child: Text(labelFor(value), textAlign: TextAlign.center),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
