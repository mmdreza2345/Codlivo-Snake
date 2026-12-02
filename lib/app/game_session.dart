import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import '../game/engine/snake_engine.dart';
import '../services/platform_services.dart';
import '../services/preferences.dart';

class GameSession extends ChangeNotifier {
  GameSession({
    required TickerProvider tickerProvider,
    required PreferencesController preferences,
    required this._platform,
  }) : _preferences = preferences,
       engine = SnakeEngine(
         mode: preferences.mode,
         difficulty: preferences.difficulty,
       ) {
    _ticker = tickerProvider.createTicker(_tick);
  }

  final PreferencesController _preferences;
  final PlatformServices _platform;
  final SnakeEngine engine;
  final _interpolation = _Interpolation();
  late final Ticker _ticker;

  Duration _lastFrame = Duration.zero;
  Duration _accumulated = Duration.zero;
  bool _hasMoved = false;
  bool _interpolate = true;
  bool newHighScore = false;

  int get highScore => _preferences.highScore(engine.mode, engine.difficulty);
  ValueListenable<double> get interpolation => _interpolation;

  set interpolate(bool value) {
    _interpolate = value;
    if (!value) _interpolation.value = 1;
  }

  void start() {
    engine.start();
    _startTicker();
    notifyListeners();
  }

  void restart() {
    _ticker.stop();
    engine.restart();
    newHighScore = false;
    _hasMoved = false;
    _interpolation.value = 1;
    start();
  }

  void pause() {
    if (engine.status != GameStatus.running) return;
    engine.pause();
    _ticker.stop();
    _hasMoved = false;
    _interpolation.value = 1;
    notifyListeners();
  }

  void resume() {
    if (engine.status != GameStatus.paused) return;
    engine.resume();
    _startTicker();
    notifyListeners();
  }

  void turn(Direction direction) {
    if (engine.status == GameStatus.running) engine.queueDirection(direction);
  }

  void _startTicker() {
    _lastFrame = Duration.zero;
    _accumulated = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    final delta = elapsed - _lastFrame;
    _lastFrame = elapsed;
    // Bound catch-up after a long frame so players can see and react to play.
    const largestFrame = Duration(milliseconds: 250);
    _accumulated += delta > largestFrame ? largestFrame : delta;

    var changed = false;
    var stepped = false;
    while (_accumulated >= engine.stepDuration &&
        engine.status == GameStatus.running) {
      _accumulated -= engine.stepDuration;
      final result = engine.step();
      _hasMoved = true;
      stepped = true;
      if (result == StepResult.ate || result == StepResult.victory) {
        _recordScore();
        unawaited(
          _platform.playEat(
            sound: _preferences.soundEnabled,
            haptics: _preferences.hapticsEnabled,
          ),
        );
        changed = true;
      }
      if (engine.status != GameStatus.running) {
        _ticker.stop();
        changed = true;
      }
    }

    final progress =
        _hasMoved && _interpolate && engine.status == GameStatus.running
        ? _accumulated.inMicroseconds / engine.stepDuration.inMicroseconds
        : 1.0;
    _interpolation.update(progress, stepped: stepped);
    if (changed) notifyListeners();
  }

  void _recordScore() {
    if (engine.score <= highScore) return;
    newHighScore = true;
    unawaited(
      _preferences.recordHighScore(
        engine.mode,
        engine.difficulty,
        engine.score,
      ),
    );
  }

  @override
  void dispose() {
    _ticker.dispose();
    _interpolation.dispose();
    super.dispose();
  }
}

class _Interpolation extends ValueNotifier<double> {
  _Interpolation() : super(1);

  void update(double progress, {required bool stepped}) {
    if (stepped && value == progress) {
      notifyListeners();
    } else {
      value = progress;
    }
  }
}
