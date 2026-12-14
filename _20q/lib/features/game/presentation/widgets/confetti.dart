import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A one-shot burst of confetti drawn over its child.
class Confetti extends StatefulWidget {
  const Confetti({super.key, this.particles = 140, this.seed = 0});
  final int particles;
  final int seed;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..forward();

  late final List<_Particle> _particles = () {
    final random = math.Random(widget.seed);
    const colors = [
      Color(0xFFFFC857),
      Color(0xFFE9724C),
      Color(0xFF17223B),
      Color(0xFF3BB273),
      Color(0xFF4D9DE0),
      Color(0xFFE15554),
    ];
    return List.generate(widget.particles, (_) {
      final angle = -math.pi / 2 + (random.nextDouble() - 0.5) * 1.9;
      final speed = 0.9 + random.nextDouble() * 1.1;
      return _Particle(
        origin: random.nextDouble(),
        vx: math.cos(angle) * speed * 0.55,
        vy: math.sin(angle) * speed * 1.5,
        spin: (random.nextDouble() - 0.5) * 18,
        size: 5 + random.nextDouble() * 7,
        color: colors[random.nextInt(colors.length)],
      );
    });
  }();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomPaint(
        size: Size.infinite,
        painter: _ConfettiPainter(_particles, _controller.value),
      ),
    ),
  );
}

class _Particle {
  const _Particle({
    required this.origin,
    required this.vx,
    required this.vy,
    required this.spin,
    required this.size,
    required this.color,
  });
  final double origin;
  final double vx;
  final double vy;
  final double spin;
  final double size;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.particles, this.t);
  final List<_Particle> particles;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    const gravity = 2.6;
    final paint = Paint();
    final fade = t < 0.75 ? 1.0 : (1 - t) / 0.25;
    for (final p in particles) {
      // Launched from the bottom, arcing up and falling back down.
      final x = size.width * (0.25 + 0.5 * p.origin) + p.vx * t * size.width;
      final y = size.height * (1.02 + p.vy * t + 0.5 * gravity * t * t);
      paint.color = p.color.withValues(alpha: fade.clamp(0.0, 1.0));
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(p.spin * t)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.55,
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
