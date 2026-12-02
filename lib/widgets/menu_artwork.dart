import 'package:flutter/material.dart';

import '../app/snake_theme.dart';

/// A static illustration composed from the same dots and colors as the game.
class MenuArtwork extends StatelessWidget {
  const MenuArtwork({super.key});

  @override
  Widget build(BuildContext context) {
    return const RepaintBoundary(
      child: AspectRatio(
        aspectRatio: 1,
        child: CustomPaint(painter: _MenuArtworkPainter()),
      ),
    );
  }
}

class _MenuArtworkPainter extends CustomPainter {
  const _MenuArtworkPainter();

  static const _cells = 14;
  static const _body = [
    (9, 4),
    (8, 4),
    (7, 4),
    (6, 4),
    (5, 4),
    (5, 5),
    (5, 6),
    (5, 7),
    (6, 7),
    (7, 7),
    (8, 7),
    (8, 8),
    (8, 9),
    (7, 9),
    (6, 9),
    (5, 9),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.shortestSide / _cells;
    Offset center(int x, int y) => Offset((x + 0.5) * cell, (y + 0.5) * cell);
    final grid = Paint()..color = const Color(0xff272b34);
    for (var row = 0; row < _cells; row++) {
      for (var column = 0; column < _cells; column++) {
        canvas.drawCircle(center(column, row), cell * 0.047, grid);
      }
    }

    final snake = Paint()..color = snakeBlue;
    for (var index = _body.length - 1; index > 0; index--) {
      final (x, y) = _body[index];
      final radius = cell * (0.465 - index / _body.length * 0.225);
      canvas.drawCircle(center(x, y), radius, snake);
    }
    final head = center(_body.first.$1, _body.first.$2);
    canvas.drawCircle(head, cell * 0.49, snake);
    canvas.drawCircle(center(11, 4), cell * 0.21, snake);

    final eyes = Paint()..color = snakeBackground;
    canvas.drawCircle(
      head + Offset(cell * 0.15, -cell * 0.15),
      cell * 0.057,
      eyes,
    );
    canvas.drawCircle(
      head + Offset(cell * 0.15, cell * 0.15),
      cell * 0.057,
      eyes,
    );
  }

  @override
  bool shouldRepaint(covariant _MenuArtworkPainter oldDelegate) => false;
}
