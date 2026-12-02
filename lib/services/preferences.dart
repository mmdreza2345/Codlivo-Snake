import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../game/models/game_rules.dart';

enum AppLanguage {
  english(Locale('en')),
  persian(Locale('fa'));

  const AppLanguage(this.locale);
  final Locale locale;
}

class PreferencesController extends ChangeNotifier {
  PreferencesController._(this._store)
    : _values = {for (final key in _store.getKeys()) key: _store.get(key)};

  static Future<PreferencesController> load() async =>
      PreferencesController._(await SharedPreferences.getInstance());

  final SharedPreferences _store;
  final Map<String, Object?> _values;
  Future<void> _pendingWrite = Future.value();

  GameMode get mode =>
      _readEnum('game_mode', GameMode.values, GameMode.classic);
  Difficulty get difficulty =>
      _readEnum('difficulty', Difficulty.values, Difficulty.normal);
  AppLanguage get language =>
      _readEnum('language', AppLanguage.values, AppLanguage.english);
  bool get soundEnabled => _read<bool>('sound_enabled') ?? false;
  bool get hapticsEnabled => _read<bool>('haptics_enabled') ?? false;
  bool get directionButtonsEnabled =>
      _read<bool>('direction_buttons_enabled') ?? false;

  Future<void> setMode(GameMode mode) => _write('game_mode', mode.name);
  Future<void> setDifficulty(Difficulty difficulty) =>
      _write('difficulty', difficulty.name);
  Future<void> setLanguage(AppLanguage language) =>
      _write('language', language.name);
  Future<void> setSoundEnabled(bool enabled) =>
      _write('sound_enabled', enabled);
  Future<void> setHapticsEnabled(bool enabled) =>
      _write('haptics_enabled', enabled);
  Future<void> setDirectionButtonsEnabled(bool enabled) =>
      _write('direction_buttons_enabled', enabled);

  int highScore(GameMode mode, Difficulty difficulty) =>
      _read<int>(_scoreKey(mode, difficulty)) ?? 0;

  Future<bool> recordHighScore(
    GameMode mode,
    Difficulty difficulty,
    int score,
  ) async {
    if (score <= highScore(mode, difficulty)) return false;
    await _write(_scoreKey(mode, difficulty), score);
    return true;
  }

  Future<void> _write(String key, Object value) {
    if (_values[key] == value) return _pendingWrite;
    _values[key] = value;

    // Desktop stores may rewrite one file for every change.
    _pendingWrite = _pendingWrite.then((_) async {
      try {
        final saved = await switch (value) {
          final bool value => _store.setBool(key, value),
          final int value => _store.setInt(key, value),
          final String value => _store.setString(key, value),
          _ => throw ArgumentError.value(value, 'value'),
        };
        if (!saved) debugPrint('Could not save preference $key.');
      } on Exception catch (error) {
        debugPrint('Could not save preference $key: $error');
      }
    });
    notifyListeners();
    return _pendingWrite;
  }

  T? _read<T>(String key) {
    final value = _values[key];
    return value is T ? value : null;
  }

  T _readEnum<T extends Enum>(String key, List<T> values, T fallback) {
    final name = _read<String>(key);
    return values.firstWhere(
      (value) => value.name == name,
      orElse: () => fallback,
    );
  }

  static String _scoreKey(GameMode mode, Difficulty difficulty) =>
      'high_score.${mode.name}.${difficulty.name}';
}
