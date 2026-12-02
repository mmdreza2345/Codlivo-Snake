import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../localization/app_localizations.dart';
import '../screens/main_menu_screen.dart';
import '../services/platform_services.dart';
import '../services/preferences.dart';
import 'snake_theme.dart';

class CodlivoSnakeApp extends StatelessWidget {
  const CodlivoSnakeApp({
    super.key,
    required this.preferences,
    this.platform = const PlatformServices(),
  });

  final PreferencesController preferences;
  final PlatformServices platform;
  static final _theme = snakeTheme();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: preferences,
      builder: (context, child) {
        return MaterialApp(
          title: 'Codlivo Snake',
          debugShowCheckedModeBanner: false,
          theme: _theme,
          locale: preferences.language.locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) {
            return CallbackShortcuts(
              bindings: {
                const SingleActivator(
                  LogicalKeyboardKey.f11,
                  includeRepeats: false,
                ): () =>
                    unawaited(platform.toggleFullscreen()),
              },
              child: child!,
            );
          },
          home: MainMenuScreen(preferences: preferences, platform: platform),
        );
      },
    );
  }
}
