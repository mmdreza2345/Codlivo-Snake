import 'dart:math';

import 'package:codlivo_snake/game/engine/snake_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SnakeEngine', () {
    test('advances one grid cell in each of the four directions', () {
      final engine = _engine(columns: 7, rows: 7)..start();

      expect(engine.step(), StepResult.moved);
      expect(engine.body.first, const Cell(4, 3));
      for (final (direction, expectedHead) in [
        (Direction.down, const Cell(4, 4)),
        (Direction.left, const Cell(3, 4)),
        (Direction.up, const Cell(3, 3)),
      ]) {
        expect(engine.queueDirection(direction), isTrue);
        expect(engine.step(), StepResult.moved);
        expect(engine.body.first, expectedHead);
      }
      expect(engine.body, const [Cell(3, 3), Cell(3, 4), Cell(4, 4)]);
      expect(engine.previousBody, const [Cell(3, 4), Cell(4, 4), Cell(4, 3)]);
      expect(engine.body.clear, throwsUnsupportedError);
      expect(engine.previousBody.clear, throwsUnsupportedError);
    });

    test('rejects repeats and immediate reversals', () {
      final engine = _engine()..start();

      expect(engine.queueDirection(Direction.right), isFalse);
      expect(engine.queueDirection(Direction.left), isFalse);
      expect(engine.queueDirection(Direction.up), isTrue);
      expect(engine.queueDirection(Direction.up), isFalse);
      expect(engine.queueDirection(Direction.down), isFalse);
      expect(engine.step(), StepResult.moved);
      expect(engine.body.first, const Cell(2, 1));
    });

    test('buffers two rapid turns and applies only one per step', () {
      final engine = _engine();

      expect(engine.queueDirection(Direction.up), isTrue);
      expect(engine.queueDirection(Direction.left), isTrue);
      expect(engine.queueDirection(Direction.down), isFalse);
      engine.start();

      expect(engine.step(), StepResult.moved);
      expect(engine.direction, Direction.up);
      expect(engine.body.first, const Cell(2, 1));
      expect(engine.queueDirection(Direction.right), isFalse);
      expect(engine.queueDirection(Direction.down), isTrue);
      expect(engine.step(), StepResult.moved);
      expect(engine.body.first, const Cell(1, 1));
      expect(engine.step(), StepResult.moved);
      expect(engine.body.first, const Cell(1, 2));
    });

    test('places food in every vacant cell and excludes occupied cells', () {
      final placements = <Cell?>{};
      final first = _engine(columns: 4, rows: 2);
      for (var index = 0; index < 4 * 2 - first.body.length; index++) {
        final engine = _engine(columns: 4, rows: 2, foodIndices: [index]);
        expect(engine.body, isNot(contains(engine.food)));
        placements.add(engine.food);
      }
      expect(
        placements,
        equals({
          const Cell(0, 0),
          const Cell(1, 0),
          const Cell(2, 0),
          const Cell(3, 0),
          const Cell(3, 1),
        }),
      );
    });

    test(
      'retains the tail, awards ten points, respawns food, and speeds up',
      () {
        final engine = _engine(foodIndices: [10, 14])..start();
        final initial = engine.body;
        final interval = engine.stepDuration;

        expect(engine.food, const Cell(3, 2));
        expect(engine.step(), StepResult.ate);
        expect(engine.body, [const Cell(3, 2), ...initial]);
        expect(engine.previousBody, initial);
        expect(engine.score, 10);
        expect(engine.food, const Cell(3, 3));
        expect(engine.stepDuration, lessThan(interval));

        engine.queueDirection(Direction.down);
        expect(engine.step(), StepResult.ate);
        expect(engine.score, 20);
        expect(engine.body.length, 5);
        expect(engine.body, isNot(contains(engine.food)));
      },
    );

    test('ends a classic game when the snake hits any of the four walls', () {
      for (final (setup, direction, safeSteps, edge) in [
        (null, Direction.up, 2, const Cell(2, 0)),
        (null, Direction.right, 2, const Cell(4, 2)),
        (null, Direction.down, 2, const Cell(2, 4)),
        (Direction.up, Direction.left, 2, const Cell(0, 1)),
      ]) {
        final engine = _engine()..start();
        if (setup != null) {
          expect(engine.queueDirection(setup), isTrue);
          expect(engine.step(), StepResult.moved);
        }
        engine.queueDirection(direction);
        for (var index = 0; index < safeSteps; index++) {
          expect(engine.step(), StepResult.moved);
        }

        expect(engine.body.first, edge);
        expect(engine.step(), StepResult.gameOver);
        expect(engine.status, GameStatus.gameOver);
        expect(engine.body.first, edge);
        expect(engine.previousBody, engine.body);
        expect(engine.step(), StepResult.idle);
      }
    });

    test('detects a collision with the body', () {
      final engine = _engine(foodIndices: [10, 14])..start();
      expect(engine.step(), StepResult.ate);
      engine.queueDirection(Direction.down);
      expect(engine.step(), StepResult.ate);
      engine.queueDirection(Direction.left);
      expect(engine.step(), StepResult.moved);
      engine.queueDirection(Direction.up);

      expect(engine.step(), StepResult.gameOver);
      expect(engine.status, GameStatus.gameOver);
      expect(engine.body.first, const Cell(2, 3));
      expect(engine.score, 20);
    });

    test('allows the head to enter the cell that the tail vacates', () {
      final engine = _engine(foodIndices: [10])..start();
      expect(engine.step(), StepResult.ate);
      engine.queueDirection(Direction.down);
      expect(engine.step(), StepResult.moved);
      engine.queueDirection(Direction.left);
      expect(engine.step(), StepResult.moved);
      final tail = engine.body.last;
      engine.queueDirection(Direction.up);

      expect(engine.step(), StepResult.moved);
      expect(engine.body.first, tail);
      expect(engine.body.toSet().length, engine.body.length);
    });

    test('pauses movement, discards pending turns, and resumes', () {
      final engine = _engine();
      final initial = engine.body;
      expect(engine.step(), StepResult.idle);
      engine.pause();
      expect(engine.status, GameStatus.ready);
      engine.start();
      engine.queueDirection(Direction.up);
      engine.pause();

      expect(engine.status, GameStatus.paused);
      expect(engine.step(), StepResult.idle);
      expect(engine.body, initial);
      expect(engine.queueDirection(Direction.down), isFalse);
      engine.start();
      expect(engine.status, GameStatus.paused);
      engine.resume();
      expect(engine.status, GameStatus.running);
      expect(engine.step(), StepResult.moved);
      expect(engine.body.first, const Cell(3, 2));
    });

    test('restart resets score, speed, shape, status, and buffered input', () {
      final engine = _engine(foodIndices: [10, 0, 5]);
      final initial = engine.body;
      final interval = engine.stepDuration;
      engine.start();
      engine.step();
      engine.queueDirection(Direction.up);
      engine.restart();

      expect(engine.status, GameStatus.ready);
      expect(engine.body, initial);
      expect(engine.previousBody, initial);
      expect(engine.score, 0);
      expect(engine.stepDuration, interval);
      expect(engine.direction, Direction.right);
      expect(engine.food, const Cell(0, 1));
      expect(engine.step(), StepResult.idle);
      engine.start();
      expect(engine.step(), StepResult.moved);
      expect(engine.direction, Direction.right);
    });

    test('difficulty selects the initial speed and acceleration', () {
      final initialIntervals = <Duration>[];
      final acceleration = <Duration>[];
      for (final difficulty in Difficulty.values) {
        final engine = _engine(difficulty: difficulty, foodIndices: [10]);
        initialIntervals.add(engine.stepDuration);
        engine.start();
        expect(engine.step(), StepResult.ate);
        acceleration.add(initialIntervals.last - engine.stepDuration);
      }

      expect(initialIntervals[0], greaterThan(initialIntervals[1]));
      expect(initialIntervals[1], greaterThan(initialIntervals[2]));
      expect(acceleration[0], greaterThan(Duration.zero));
      expect(acceleration[0], lessThan(acceleration[1]));
      expect(acceleration[1], lessThan(acceleration[2]));
    });

    test('endless mode wraps both edges of each axis', () {
      for (final (setup, direction, destination) in [
        (null, Direction.up, const Cell(2, 4)),
        (null, Direction.right, const Cell(0, 2)),
        (null, Direction.down, const Cell(2, 0)),
        (Direction.up, Direction.left, const Cell(4, 1)),
      ]) {
        final engine = _engine(mode: GameMode.endless)..start();
        if (setup != null) {
          engine.queueDirection(setup);
          expect(engine.step(), StepResult.moved);
        }
        engine.queueDirection(direction);
        for (var index = 0; index < 3; index++) {
          expect(engine.step(), StepResult.moved);
        }
        expect(engine.status, GameStatus.running);
        expect(engine.body.first, destination);
      }
    });

    test('wins a filled board and awards points for the last food', () {
      final engine = _engine(columns: 3, rows: 2)..start();
      engine.queueDirection(Direction.up);
      expect(engine.step(), StepResult.moved);
      engine.queueDirection(Direction.left);
      expect(engine.step(), StepResult.moved);
      expect(engine.step(), StepResult.ate);
      expect(engine.food, const Cell(0, 1));
      engine.queueDirection(Direction.down);
      expect(engine.step(), StepResult.ate);
      expect(engine.food, const Cell(1, 1));
      engine.queueDirection(Direction.right);

      expect(engine.step(), StepResult.victory);
      expect(engine.status, GameStatus.victory);
      expect(engine.food, isNull);
      expect(engine.score, 30);
      expect(engine.body.toSet().length, 6);
      expect(engine.step(), StepResult.idle);
      expect(engine.queueDirection(Direction.down), isFalse);
    });

    test('produces the same states from the same seed and inputs', () {
      final first = SnakeEngine(random: Random(9753))..start();
      final second = SnakeEngine(random: Random(9753))..start();

      for (final direction in [
        Direction.up,
        Direction.left,
        Direction.down,
        Direction.right,
      ]) {
        expect(
          first.queueDirection(direction),
          second.queueDirection(direction),
        );
        expect(first.step(), second.step());
        expect(first.body, second.body);
        expect(first.food, second.food);
        expect(first.score, second.score);
      }
    });
  });
}

SnakeEngine _engine({
  int columns = 5,
  int rows = 5,
  GameMode mode = GameMode.classic,
  Difficulty difficulty = Difficulty.normal,
  List<int> foodIndices = const [],
}) => SnakeEngine(
  columns: columns,
  rows: rows,
  mode: mode,
  difficulty: difficulty,
  random: _ScriptedRandom(foodIndices),
);

final class _ScriptedRandom implements Random {
  _ScriptedRandom(this.values);

  final List<int> values;
  int _index = 0;

  @override
  int nextInt(int max) {
    if (_index == values.length) return 0;
    return RangeError.checkValueInInterval(values[_index++], 0, max - 1);
  }

  @override
  bool nextBool() => throw UnsupportedError('This test uses nextInt.');

  @override
  double nextDouble() => throw UnsupportedError('This test uses nextInt.');
}
