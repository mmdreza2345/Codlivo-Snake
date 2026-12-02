enum GameMode { classic, endless }

enum Difficulty {
  easy(initialMilliseconds: 230, minimumMilliseconds: 95, acceleration: 5),
  normal(initialMilliseconds: 180, minimumMilliseconds: 75, acceleration: 6),
  hard(initialMilliseconds: 135, minimumMilliseconds: 60, acceleration: 7);

  const Difficulty({
    required this.initialMilliseconds,
    required this.minimumMilliseconds,
    required this.acceleration,
  });

  final int initialMilliseconds;
  final int minimumMilliseconds;
  final int acceleration;
}

enum Direction {
  up(0, -1),
  right(1, 0),
  down(0, 1),
  left(-1, 0);

  const Direction(this.dx, this.dy);

  final int dx;
  final int dy;

  Direction get opposite => switch (this) {
    up => down,
    right => left,
    down => up,
    left => right,
  };
}

enum GameStatus { ready, running, paused, gameOver, victory }

enum StepResult { idle, moved, ate, gameOver, victory }
