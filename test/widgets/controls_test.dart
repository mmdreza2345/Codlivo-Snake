import 'package:codlivo_snake/app/codlivo_snake_app.dart';
import 'package:codlivo_snake/game/engine/snake_engine.dart';
import 'package:codlivo_snake/game/rendering/snake_board.dart';
import 'package:codlivo_snake/services/preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'desktop arrows and WASD buffer turns and ignore key repeats',
    (tester) async {
      await _mount(tester);
      final engine = await _play(tester);
      final head = engine.body.first;

      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.pump(engine.stepDuration);
      expect(engine.direction, Direction.up);
      expect(engine.body.first, Cell(head.x, head.y - 1));

      await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump(engine.stepDuration);
      expect(engine.direction, Direction.left);
      expect(engine.body.first, Cell(head.x - 1, head.y - 1));

      await tester.pump(engine.stepDuration);
      expect(engine.direction, Direction.left);
      expect(engine.body.first, Cell(head.x - 2, head.y - 1));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.linux),
  );

  testWidgets(
    'desktop Space, R, Escape, and F11 control the game and window',
    (tester) async {
      const window = MethodChannel('org.codlivo.snake/window');
      final messenger = tester.binding.defaultBinaryMessenger;
      final fullscreenRequests = <bool>[];
      messenger.setMockMethodCallHandler(window, (call) async {
        if (call.method == 'getFullscreen') {
          return fullscreenRequests.lastOrNull;
        }
        if (call.method == 'setFullscreen') {
          fullscreenRequests.add(call.arguments as bool);
        }
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(window, null));

      await _mount(tester);
      final engine = await _play(tester);
      final beforePause = engine.body.first;

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(engine.status, GameStatus.paused);
      expect(engine.body.first, beforePause);
      expect(_key('resume-button'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(engine.status, GameStatus.running);
      await tester.pump(engine.stepDuration);
      expect(engine.body.first, Cell(beforePause.x + 1, beforePause.y));

      for (final expected in [true, false]) {
        await tester.sendKeyEvent(LogicalKeyboardKey.f11);
        await tester.pump();
        expect(fullscreenRequests.last, expected);
      }

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(engine.status, GameStatus.paused);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
      await tester.pump();
      expect(engine.status, GameStatus.running);
      expect(engine.score, 0);
      expect(engine.body.first, Cell(engine.columns ~/ 2, engine.rows ~/ 2));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_key('play-button'), findsOneWidget);
      expect(_key('game-board'), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'Android swipes reject ambiguous drags and turn once per swipe',
    (tester) async {
      await _mount(tester);
      final engine = await _play(tester);
      final input = _key('board-input');
      final initial = engine.body.first;

      await tester.drag(input, const Offset(45, -45));
      await tester.pump(engine.stepDuration);
      expect(engine.body.first, Cell(initial.x + 1, initial.y));

      final curvedSwipe = await tester.startGesture(tester.getCenter(input));
      await curvedSwipe.moveBy(const Offset(0, -40));
      await curvedSwipe.moveBy(const Offset(-65, 0));
      await curvedSwipe.up();
      await tester.pump(engine.stepDuration);
      expect(engine.direction, Direction.up);
      await tester.pump(engine.stepDuration);
      expect(engine.body.first, Cell(initial.x + 1, initial.y - 2));

      for (final (drag, direction, head) in [
        (const Offset(-45, 0), Direction.left, Cell(initial.x, initial.y - 2)),
        (const Offset(0, 45), Direction.down, Cell(initial.x, initial.y - 1)),
        (
          const Offset(45, 0),
          Direction.right,
          Cell(initial.x + 1, initial.y - 1),
        ),
      ]) {
        await tester.drag(input, drag);
        await tester.pump(engine.stepDuration);
        expect(engine.direction, direction);
        expect(engine.body.first, head);
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'Android optional buttons turn, pause, resume, and restart',
    (tester) async {
      await _mount(tester);
      await tester.tap(_key('settings-button'));
      await tester.pumpAndSettle();
      await tester.tap(_key('controls-switch'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      final engine = await _play(tester);
      final startingHead = engine.body.first;
      await tester.tap(_key('direction-up'));
      await tester.pump(engine.stepDuration);
      expect(engine.body.first, Cell(startingHead.x, startingHead.y - 1));

      await tester.tap(_key('pause-button'));
      await tester.pumpAndSettle();
      expect(engine.status, GameStatus.paused);
      await tester.tap(_key('resume-button'));
      await tester.pump();
      expect(engine.status, GameStatus.running);

      await tester.tap(_key('pause-button'));
      await tester.pumpAndSettle();
      await tester.tap(_key('restart-button'));
      await tester.pump();
      expect(engine.status, GameStatus.running);
      expect(engine.body.first, Cell(engine.columns ~/ 2, engine.rows ~/ 2));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _mount(WidgetTester tester) async {
  if (defaultTargetPlatform == TargetPlatform.android) {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 780);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }
  SharedPreferences.setMockInitialValues({});
  final preferences = await PreferencesController.load();
  addTearDown(preferences.dispose);
  await tester.pumpWidget(CodlivoSnakeApp(preferences: preferences));
  await tester.pumpAndSettle();
}

Future<SnakeEngine> _play(WidgetTester tester) async {
  await tester.tap(_key('play-button'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  return tester.widget<SnakeBoard>(_key('game-board')).engine;
}
