import 'package:flutter/material.dart';

import '../app/snake_theme.dart';

class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CustomPaint(size: Size.square(25), painter: _BrandPainter()),
          const SizedBox(width: 9),
          const Text(
            'CODLIVO',
            style: TextStyle(
              color: snakeInk,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 2.0,
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandPainter extends CustomPainter {
  const _BrandPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 25;
    canvas.scale(scale);
    final paint = Paint()..color = snakeBlue;
    canvas.drawCircle(const Offset(6, 18), 2.1, paint);
    canvas.drawCircle(const Offset(9, 13), 2.6, paint);
    canvas.drawCircle(const Offset(13, 8), 3.1, paint);
    canvas.drawCircle(const Offset(19, 9), 3.7, paint);
    canvas.drawCircle(
      const Offset(20.5, 8.4),
      0.62,
      paint..color = snakeBackground,
    );
  }

  @override
  bool shouldRepaint(covariant _BrandPainter oldDelegate) => false;
}

class HeaderIcon extends StatelessWidget {
  const HeaderIcon({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      icon: Icon(icon, size: 21),
    );
  }
}

class PageHeading extends StatelessWidget {
  const PageHeading({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const BackButton(),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 29, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
