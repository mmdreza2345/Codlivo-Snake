import 'package:codlivo_snake/game/models/game_rules.dart';
import 'package:codlivo_snake/services/preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('keeps the highest score for each mode and difficulty', () async {
    final preferences = await PreferencesController.load();
    addTearDown(preferences.dispose);
    expect(preferences.highScore(GameMode.classic, Difficulty.normal), 0);

    final updates = await Future.wait([
      preferences.recordHighScore(GameMode.classic, Difficulty.normal, 10),
      preferences.recordHighScore(GameMode.classic, Difficulty.normal, 30),
      preferences.recordHighScore(GameMode.classic, Difficulty.normal, 20),
      preferences.recordHighScore(GameMode.classic, Difficulty.normal, 30),
      preferences.recordHighScore(GameMode.endless, Difficulty.hard, 50),
    ]);
    expect(updates, [true, true, false, false, true]);

    final store = await SharedPreferences.getInstance();
    await store.reload();
    final reloaded = await PreferencesController.load();
    addTearDown(reloaded.dispose);
    expect(reloaded.highScore(GameMode.classic, Difficulty.normal), 30);
    expect(reloaded.highScore(GameMode.endless, Difficulty.hard), 50);
    expect(reloaded.highScore(GameMode.classic, Difficulty.hard), 0);
    expect(reloaded.highScore(GameMode.endless, Difficulty.normal), 0);
  });

  test('loads defaults and restores all saved options', () async {
    final preferences = await PreferencesController.load();
    addTearDown(preferences.dispose);
    expect(preferences.mode, GameMode.classic);
    expect(preferences.difficulty, Difficulty.normal);
    expect(preferences.language, AppLanguage.english);
    expect(preferences.soundEnabled, isFalse);
    expect(preferences.hapticsEnabled, isFalse);
    expect(preferences.directionButtonsEnabled, isFalse);

    await preferences.setMode(GameMode.endless);
    await preferences.setDifficulty(Difficulty.hard);
    await preferences.setLanguage(AppLanguage.persian);
    await preferences.setSoundEnabled(true);
    await preferences.setHapticsEnabled(true);
    await preferences.setDirectionButtonsEnabled(true);

    final store = await SharedPreferences.getInstance();
    await store.reload();
    final reloaded = await PreferencesController.load();
    addTearDown(reloaded.dispose);
    expect(reloaded.mode, GameMode.endless);
    expect(reloaded.difficulty, Difficulty.hard);
    expect(reloaded.language, AppLanguage.persian);
    expect(reloaded.soundEnabled, isTrue);
    expect(reloaded.hapticsEnabled, isTrue);
    expect(reloaded.directionButtonsEnabled, isTrue);
  });

  test('uses defaults for unrecognized stored enum values', () async {
    SharedPreferences.setMockInitialValues({
      'game_mode': 'unknown',
      'difficulty': 'unknown',
      'language': 'unknown',
    });
    final preferences = await PreferencesController.load();
    addTearDown(preferences.dispose);

    expect(preferences.mode, GameMode.classic);
    expect(preferences.difficulty, Difficulty.normal);
    expect(preferences.language, AppLanguage.english);
  });
}
