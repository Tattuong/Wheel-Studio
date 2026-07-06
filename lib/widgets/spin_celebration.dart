import 'dart:math';

import 'package:flutter/material.dart';

/// Brief burst animation when spin effects are enabled.
class SpinCelebration extends StatefulWidget {
  final int trigger;
  final Widget child;

  const SpinCelebration({super.key, required this.trigger, required this.child});

  @override
  State<SpinCelebration> createState() => _SpinCelebrationState();
}

class _SpinCelebrationState extends State<SpinCelebration> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  final _particles = <_Particle>[];
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _ctrl.addListener(() => setState(() {}));
    _ctrl.addStatusListener((s) {
      if (s == AnimationStatus.completed) _particles.clear();
    });
  }

  @override
  void didUpdateWidget(covariant SpinCelebration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger && widget.trigger > 0) _burst();
  }

  void _burst() {
    _particles
      ..clear()
      ..addAll(List.generate(18, (i) {
        final angle = _random.nextDouble() * pi * 2;
        final speed = 80 + _random.nextDouble() * 120;
        return _Particle(
          color: [const Color(0xFFFF7675), const Color(0xFF6C5CE7), const Color(0xFF00B894), const Color(0xFFFFB020)][i % 4],
          dx: cos(angle) * speed,
          dy: sin(angle) * speed,
          size: 6 + _random.nextDouble() * 6,
        );
      }));
    _ctrl.forward(from: 0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        widget.child,
        if (_ctrl.isAnimating)
          IgnorePointer(
            child: CustomPaint(
              size: const Size(320, 320),
              painter: _BurstPainter(particles: _particles, progress: _ctrl.value),
            ),
          ),
      ],
    );
  }
}

class _Particle {
  final Color color;
  final double dx;
  final double dy;
  final double size;

  const _Particle({required this.color, required this.dx, required this.dy, required this.size});
}

class _BurstPainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;

  _BurstPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final fade = (1 - progress).clamp(0.0, 1.0);
    for (final p in particles) {
      final paint = Paint()..color = p.color.withValues(alpha: fade);
      final offset = center + Offset(p.dx * progress, p.dy * progress);
      canvas.drawCircle(offset, p.size * fade, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.particles != particles;
}
