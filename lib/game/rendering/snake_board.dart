import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../engine/snake_engine.dart';

/// Draws the grid once and repaints the game pieces as movement interpolates.
class SnakeBoard extends StatelessWidget {
  const SnakeBoard({super.key, required this.engine, required this.progress});

  static const backgroundColor = Color(0xff08090b);
  static const snakeColor = Color(0xff3970f5);

  final SnakeEngine engine;
  final ValueListenable<double> progress;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: backgroundColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: _GridPainter(engine.columns, engine.rows),
              isComplex: true,
            ),
          ),
          RepaintBoundary(
            child: CustomPaint(
              painter: _PiecesPainter(engine, progress),
              willChange: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _BoardGeometry {
  _BoardGeometry(Size size, int columns, int rows)
    : cellSize = math.min(size.width / columns, size.height / rows) {
    final width = cellSize * columns;
    final height = cellSize * rows;
    bounds = Rect.fromLTWH(
      (size.width - width) / 2,
      (size.height - height) / 2,
      width,
      height,
    );
  }

  final double cellSize;
  late final Rect bounds;

  Offset center(double x, double y) => Offset(
    bounds.left + (x + 0.5) * cellSize,
    bounds.top + (y + 0.5) * cellSize,
  );
}

class _GridPainter extends CustomPainter {
  _GridPainter(this.columns, this.rows);

  final int columns;
  final int rows;
  final Paint _dot = Paint()..color = const Color(0xff262a33);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final geometry = _BoardGeometry(size, columns, rows);
    final radius = math.min(geometry.cellSize * 0.06, 1.2);
    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        canvas.drawCircle(
          geometry.center(column.toDouble(), row.toDouble()),
          radius,
          _dot,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) =>
      columns != oldDelegate.columns || rows != oldDelegate.rows;
}

class _PiecesPainter extends CustomPainter {
  _PiecesPainter(this.engine, this.progress) : super(repaint: progress);

  final SnakeEngine engine;
  final ValueListenable<double> progress;
  final Paint _snake = Paint()..color = SnakeBoard.snakeColor;
  final Paint _eye = Paint()..color = SnakeBoard.backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final geometry = _BoardGeometry(size, engine.columns, engine.rows);
    final cellSize = geometry.cellSize;
    final wraps = engine.mode == GameMode.endless;
    final progress = this.progress.value.clamp(0.0, 1.0).toDouble();
    final bounds = geometry.bounds;

    canvas.save();
    canvas.clipRect(bounds);
    final food = engine.food;
    if (food != null) {
      canvas.drawCircle(
        geometry.center(food.x.toDouble(), food.y.toDouble()),
        cellSize * 0.26,
        _snake,
      );
    }

    final body = engine.body;
    final previousBody = engine.previousBody;
    final heading = switch (engine.direction) {
      Direction.up => const Offset(0, -1),
      Direction.right => const Offset(1, 0),
      Direction.down => const Offset(0, 1),
      Direction.left => const Offset(-1, 0),
    };
    final eyeForward = heading * (cellSize * 0.14);
    final eyeSide = Offset(-heading.dy, heading.dx) * (cellSize * 0.145);

    for (var index = body.length - 1; index >= 0; index--) {
      final cell = body[index];
      // A newly appended tail segment starts where the previous tail ended.
      final previous = index < previousBody.length
          ? previousBody[index]
          : previousBody.last;
      final x = _interpolate(
        previous.x,
        cell.x,
        engine.columns,
        progress,
        wraps,
      );
      final y = _interpolate(previous.y, cell.y, engine.rows, progress, wraps);
      var center = geometry.center(x, y);
      if (wraps) {
        center = Offset(
          bounds.left + (center.dx - bounds.left) % bounds.width,
          bounds.top + (center.dy - bounds.top) % bounds.height,
        );
      }

      final isHead = index == 0;
      final taper = isHead ? 0.46 : 0.42 - 0.115 * index / (body.length - 1);
      final radius = cellSize * taper;
      _drawSegment(
        canvas,
        center,
        radius,
        isHead,
        eyeForward,
        eyeSide,
        cellSize,
      );

      if (wraps) {
        // A moving circle can straddle a single edge on each grid step.
        final edgeOffset = _oppositeEdge(center, radius, bounds);
        if (edgeOffset != Offset.zero) {
          _drawSegment(
            canvas,
            center + edgeOffset,
            radius,
            isHead,
            eyeForward,
            eyeSide,
            cellSize,
          );
        }
      }
    }
    canvas.restore();
  }

  double _interpolate(
    int from,
    int to,
    int cells,
    double progress,
    bool wraps,
  ) {
    var target = to;
    if (wraps && (to - from).abs() > 1) {
      target += to > from ? -cells : cells;
    }
    return lerpDouble(from, target, progress)!;
  }

  Offset _oppositeEdge(Offset center, double radius, Rect bounds) {
    if (center.dx - radius < bounds.left) return Offset(bounds.width, 0);
    if (center.dx + radius > bounds.right) return Offset(-bounds.width, 0);
    if (center.dy - radius < bounds.top) return Offset(0, bounds.height);
    if (center.dy + radius > bounds.bottom) return Offset(0, -bounds.height);
    return Offset.zero;
  }

  void _drawSegment(
    Canvas canvas,
    Offset center,
    double radius,
    bool isHead,
    Offset eyeForward,
    Offset eyeSide,
    double cellSize,
  ) {
    canvas.drawCircle(center, radius, _snake);
    if (isHead) {
      final eyeCenter = center + eyeForward;
      final eyeRadius = cellSize * 0.065;
      canvas.drawCircle(eyeCenter - eyeSide, eyeRadius, _eye);
      canvas.drawCircle(eyeCenter + eyeSide, eyeRadius, _eye);
    }
  }

  // Engine state can change while its identity stays the same.
  @override
  bool shouldRepaint(_PiecesPainter oldDelegate) => true;
}
