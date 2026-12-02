import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../localization/app_localizations.dart';
import '../engine/snake_engine.dart';

Direction? directionForKey(LogicalKeyboardKey key) {
  return switch (key) {
    LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.keyW => Direction.up,
    LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.keyD => Direction.right,
    LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.keyS => Direction.down,
    LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.keyA => Direction.left,
    _ => null,
  };
}

class SwipeInput extends StatefulWidget {
  const SwipeInput({
    super.key,
    required this.enabled,
    required this.onDirection,
    required this.child,
  });

  final bool enabled;
  final ValueChanged<Direction> onDirection;
  final Widget child;

  @override
  State<SwipeInput> createState() => _SwipeInputState();
}

class _SwipeInputState extends State<SwipeInput> {
  Offset? _start;
  bool _handled = false;

  void _recordDown(DragDownDetails details) {
    _start = details.localPosition;
    _handled = false;
  }

  void _track(DragUpdateDetails details) {
    final start = _start;
    if (_handled || start == null || !widget.enabled) return;
    final distance = details.localPosition - start;
    final x = distance.dx.abs();
    final y = distance.dy.abs();
    const threshold = 18.0;
    const dominance = 1.22;
    if (x >= threshold && x >= y * dominance) {
      widget.onDirection(distance.dx > 0 ? Direction.right : Direction.left);
      _handled = true;
    } else if (y >= threshold && y >= x * dominance) {
      widget.onDirection(distance.dy > 0 ? Direction.down : Direction.up);
      _handled = true;
    }
  }

  void _reset() {
    _start = null;
    _handled = false;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      dragStartBehavior: DragStartBehavior.down,
      onPanDown: widget.enabled ? _recordDown : null,
      onPanUpdate: widget.enabled ? _track : null,
      onPanEnd: widget.enabled ? (_) => _reset() : null,
      onPanCancel: widget.enabled ? _reset : null,
      child: widget.child,
    );
  }
}

class DirectionPad extends StatelessWidget {
  const DirectionPad({super.key, required this.onDirection});

  final ValueChanged<Direction> onDirection;

  static const _icons = {
    Direction.up: Icons.keyboard_arrow_up_rounded,
    Direction.right: Icons.keyboard_arrow_right_rounded,
    Direction.down: Icons.keyboard_arrow_down_rounded,
    Direction.left: Icons.keyboard_arrow_left_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    Widget button(Direction direction) {
      return IconButton(
        key: ValueKey('direction-${direction.name}'),
        tooltip: strings.text(direction.name),
        onPressed: () => onDirection(direction),
        icon: Icon(_icons[direction], size: 25),
      );
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(Direction.up),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              button(Direction.left),
              const SizedBox(width: 4),
              button(Direction.down),
              const SizedBox(width: 4),
              button(Direction.right),
            ],
          ),
        ],
      ),
    );
  }
}
