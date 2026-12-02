import 'dart:collection';
import 'dart:math';

import '../models/cell.dart';
import '../models/game_rules.dart';

export '../models/cell.dart';
export '../models/game_rules.dart';

/// Advances the game by one grid cell per [step]. The caller controls timing.
/// A seeded [Random] and the same sequence of inputs produce the same game.
final class SnakeEngine {
  SnakeEngine({
    this.mode = GameMode.classic,
    this.difficulty = Difficulty.normal,
    this.columns = 20,
    this.rows = 24,
    Random? random,
  }) : _random = random ?? Random() {
    RangeError.checkValueInInterval(columns, 3, 1 << 16, 'columns');
    RangeError.checkValueInInterval(rows, 2, 1 << 16, 'rows');
    restart();
  }

  static const _pointsPerFood = 10;
  static const _turnBufferSize = 2;

  final GameMode mode;
  final Difficulty difficulty;
  final int columns;
  final int rows;
  final Random _random;
  final _turns = Queue<Direction>();
  final _occupied = <Cell>{};

  late List<Cell> _body;
  late List<Cell> _previousBody;
  Cell? _food;
  int _score = 0;
  GameStatus _status = GameStatus.ready;
  Direction _direction = Direction.right;

  /// Immutable snapshots ordered from head to tail.
  List<Cell> get body => _body;
  List<Cell> get previousBody => _previousBody;
  Cell? get food => _food;
  int get score => _score;
  GameStatus get status => _status;
  Direction get direction => _direction;

  Duration get stepDuration {
    final milliseconds =
        difficulty.initialMilliseconds -
        (_score ~/ _pointsPerFood) * difficulty.acceleration;
    return Duration(
      milliseconds: max(difficulty.minimumMilliseconds, milliseconds),
    );
  }

  void start() {
    if (_status == GameStatus.ready) _status = GameStatus.running;
  }

  void pause() {
    if (_status != GameStatus.running) return;
    _status = GameStatus.paused;
    _turns.clear();
    _previousBody = _body;
  }

  void resume() {
    if (_status == GameStatus.paused) _status = GameStatus.running;
  }

  void restart() {
    final headX = max(2, columns ~/ 2);
    final headY = rows ~/ 2;
    _body = List.unmodifiable([
      Cell(headX, headY),
      Cell(headX - 1, headY),
      Cell(headX - 2, headY),
    ]);
    _previousBody = _body;
    _occupied
      ..clear()
      ..addAll(_body);
    _turns.clear();
    _score = 0;
    _status = GameStatus.ready;
    _direction = Direction.right;
    _food = _placeFood();
  }

  /// Accept two intentional turns during one grid interval. Each must be legal
  /// relative to the last accepted turn, because only one is applied per step.
  bool queueDirection(Direction next) {
    if (_status != GameStatus.ready && _status != GameStatus.running) {
      return false;
    }
    final preceding = _turns.isEmpty ? _direction : _turns.last;
    if (_turns.length >= _turnBufferSize ||
        next == preceding ||
        next == preceding.opposite) {
      return false;
    }
    _turns.addLast(next);
    return true;
  }

  StepResult step() {
    if (_status != GameStatus.running) return StepResult.idle;

    final nextDirection = _turns.isEmpty ? _direction : _turns.removeFirst();
    final head = _body.first;
    final x = head.x + nextDirection.dx;
    final y = head.y + nextDirection.dy;
    if (mode == GameMode.classic &&
        (x < 0 || x >= columns || y < 0 || y >= rows)) {
      return _collide();
    }

    final nextHead = Cell(x % columns, y % rows);
    final willGrow = nextHead == _food;
    final tail = _body.last;
    // The tail vacates its cell on a normal step, even if the head enters it.
    if (_occupied.contains(nextHead) && (willGrow || nextHead != tail)) {
      return _collide();
    }

    final retainedBody = willGrow ? _body : _body.take(_body.length - 1);
    _direction = nextDirection;
    _previousBody = _body;
    _body = List.unmodifiable([nextHead, ...retainedBody]);
    if (!willGrow) _occupied.remove(tail);
    _occupied.add(nextHead);

    if (!willGrow) return StepResult.moved;

    _score += _pointsPerFood;
    _food = _placeFood();
    if (_food != null) return StepResult.ate;

    _status = GameStatus.victory;
    _turns.clear();
    return StepResult.victory;
  }

  StepResult _collide() {
    _status = GameStatus.gameOver;
    _turns.clear();
    _previousBody = _body;
    return StepResult.gameOver;
  }

  Cell? _placeFood() {
    final vacancyCount = columns * rows - _occupied.length;
    if (vacancyCount == 0) return null;

    // Choose uniformly from the vacancies with a bounded scan. Repeated random
    // guesses become expensive when only a few cells remain available.
    var vacancyIndex = _random.nextInt(vacancyCount);
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < columns; x++) {
        final cell = Cell(x, y);
        if (_occupied.contains(cell)) continue;
        if (vacancyIndex == 0) return cell;
        vacancyIndex--;
      }
    }
    throw StateError('The board vacancy count does not match its occupancy.');
  }
}
