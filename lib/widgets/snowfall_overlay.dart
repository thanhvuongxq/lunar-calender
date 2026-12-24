import 'dart:math';
import 'package:flutter/material.dart';

class SnowfallOverlay extends StatefulWidget {
  final int flakeCount;
  const SnowfallOverlay({super.key, this.flakeCount = 42});

  @override
  State<SnowfallOverlay> createState() => _SnowfallOverlayState();
}

class _SnowfallOverlayState extends State<SnowfallOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Snowflake> _flakes;

  @override
  void initState() {
    super.initState();
    final rng = Random(42);
    _flakes = List.generate(
      widget.flakeCount,
      (_) => _Snowflake(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        radius: 1.5 + rng.nextDouble() * 2.6,
        speed: 0.25 + rng.nextDouble() * 0.55,
        drift: (rng.nextDouble() - 0.5) * 0.15,
        opacity: 0.35 + rng.nextDouble() * 0.5,
      ),
    );
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) => CustomPaint(
          painter: _SnowPainter(_flakes, _controller.value),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _Snowflake {
  final double x;
  final double y;
  final double radius;
  final double speed;
  final double drift;
  final double opacity;

  _Snowflake({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.drift,
    required this.opacity,
  });
}

class _SnowPainter extends CustomPainter {
  final List<_Snowflake> flakes;
  final double t;

  _SnowPainter(this.flakes, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final f in flakes) {
      final dy = ((f.y + t * f.speed * 3.0) % 1.0) * size.height;
      final dx = ((f.x + sin(t * 2 * pi + f.y * 6) * 0.03 + t * f.drift) % 1.0) *
          size.width;
      paint.color = Colors.white.withValues(alpha: f.opacity);
      canvas.drawCircle(Offset(dx, dy), f.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SnowPainter oldDelegate) => true;
}
