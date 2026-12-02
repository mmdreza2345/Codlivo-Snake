import 'dart:io';

import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class PlatformServices {
  const PlatformServices();

  static const _window = MethodChannel('org.codlivo.snake/window');
  static bool _changingFullscreen = false;

  String get repositoryUrl =>
      const String.fromEnvironment('CODLIVO_REPOSITORY_URL');

  Future<void> toggleFullscreen() async {
    if (_changingFullscreen) return;
    _changingFullscreen = true;
    try {
      final fullscreen = await _window.invokeMethod<bool>('getFullscreen');
      await _window.invokeMethod<void>('setFullscreen', !(fullscreen ?? false));
    } on MissingPluginException {
      // A fullscreen host is absent in widget tests.
    } finally {
      _changingFullscreen = false;
    }
  }

  Future<void> playEat({required bool sound, required bool haptics}) async {
    try {
      if (Platform.isAndroid) {
        await Future.wait<void>([
          if (sound) SystemSound.play(SystemSoundType.click),
          if (haptics) HapticFeedback.lightImpact(),
        ]);
      } else if (sound) {
        await _window.invokeMethod<void>('playEat');
      }
    } on MissingPluginException {
      // Game feedback is optional and can be absent in a test host.
    }
  }

  Future<bool> openRepository() async {
    final url = Uri.tryParse(repositoryUrl);
    if (url == null || url.scheme != 'https' || url.host != 'github.com') {
      return false;
    }
    try {
      return await launchUrl(url, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  }
}
