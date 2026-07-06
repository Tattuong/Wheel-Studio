import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/wheel_tool.dart';

class LuckyWheelWidget extends StatefulWidget {
  final List<String> items;
  final WheelStyle style;
  final bool spinEffects;
  final ValueChanged<String>? onResult;

  const LuckyWheelWidget({
    super.key,
    required this.items,
    this.style = WheelStyle.classic,
    this.spinEffects = false,
    this.onResult,
  });

  @override
  State<LuckyWheelWidget> createState() => LuckyWheelWidgetState();
}

class LuckyWheelWidgetState extends State<LuckyWheelWidget> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  double _rotation = 0;
  bool _spinning = false;
  String? _lastResult;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 4200));
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _ctrl.addListener(() => setState(() {}));
    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _spinning = false;
        if (_lastResult != null) widget.onResult?.call(_lastResult!);
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  bool get isSpinning => _spinning;

  Future<String?> spin() async {
    if (_spinning || widget.items.length < 2) return null;
    _spinning = true;

    final count = widget.items.length;
    final index = Random().nextInt(count);
    final slice = 2 * pi / count;

    // Segment 0 is drawn with its center at the top pointer; landing rotation
    // brings the chosen index back under the pointer.
    final targetMod = _normalizeAngle(-index * slice);
    final currentMod = _normalizeAngle(_rotation);
    var delta = targetMod - currentMod;
    if (delta <= 0) delta += 2 * pi;

    final extraTurns = 6 + Random().nextInt(4);
    final end = _rotation + delta + extraTurns * 2 * pi;

    _anim.removeListener(_tick);
    _anim.addListener(_tick);
    _ctrl.reset();

    _startRotation = _rotation;
    _endRotation = end;
    _lastResult = widget.items[index];

    if (widget.spinEffects) {
      HapticFeedback.mediumImpact();
    }

    await _ctrl.forward(from: 0);
    _rotation = end;
    if (widget.spinEffects) {
      HapticFeedback.heavyImpact();
    }
    return _lastResult;
  }

  double _normalizeAngle(double angle) {
    var value = angle % (2 * pi);
    if (value < 0) value += 2 * pi;
    return value;
  }

  double _startRotation = 0;
  double _endRotation = 0;

  void _tick() {
    setState(() {
      _rotation = ui.lerpDouble(_startRotation, _endRotation, _anim.value) ?? _rotation;
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    if (items.isEmpty) {
      return const SizedBox(
        height: 280,
        child: Center(child: Text('Add at least 2 options')),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = min(constraints.maxWidth, 320.0);
        return SizedBox(
          width: size,
          height: size + 36,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                top: 0,
                child: CustomPaint(
                  size: Size(size, size),
                  painter: _WheelPainter(
                    items: items,
                    rotation: _rotation,
                    style: widget.style,
                  ),
                ),
              ),
              Positioned(
                top: 6,
                child: CustomPaint(
                  size: const Size(28, 36),
                  painter: _PointerPainter(),
                ),
              ),
              if (_lastResult != null && !_spinning)
                Positioned(
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _lastResult!,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _WheelPainter extends CustomPainter {
  final List<String> items;
  final double rotation;
  final WheelStyle style;

  _WheelPainter({required this.items, required this.rotation, required this.style});

  static const _palette = [
    Color(0xFF6C5CE7),
    Color(0xFFFF7675),
    Color(0xFF00B894),
    Color(0xFF0984E3),
    Color(0xFFFD79A8),
    Color(0xFFFDAB53),
    Color(0xFF74B9FF),
    Color(0xFF55EFC4),
  ];

  List<Color> get _colors => switch (style) {
        WheelStyle.gold => [
            const Color(0xFFB8860B),
            const Color(0xFFDAA520),
            const Color(0xFFFFD700),
            const Color(0xFFFFE066),
            const Color(0xFFC5A028),
            const Color(0xFFE6BE8A),
          ],
        WheelStyle.neon => [
            const Color(0xFFFF006E),
            const Color(0xFF8338EC),
            const Color(0xFF3A86FF),
            const Color(0xFF06FFA5),
            const Color(0xFFFFBE0B),
            const Color(0xFFFB5607),
          ],
        WheelStyle.classic => _palette,
      };

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    final slice = 2 * pi / items.length;
    // Align segment 0 center with the top pointer when rotation = 0.
    const pointerAngle = -pi / 2;
    final drawOffset = pointerAngle - slice / 2;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    for (var i = 0; i < items.length; i++) {
      final paint = Paint()..color = _colors[i % _colors.length];
      final startAngle = drawOffset + i * slice;
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: radius),
        startAngle,
        slice,
        true,
        paint,
      );

      final textAngle = startAngle + slice / 2;
      canvas.save();
      canvas.rotate(textAngle);
      canvas.translate(radius * 0.62, 0);
      canvas.rotate(pi / 2);

      final tp = TextPainter(
        text: TextSpan(
          text: _shortLabel(items[i]),
          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 2,
        textAlign: TextAlign.center,
      )..layout(maxWidth: radius * 0.55);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    canvas.restore();

    canvas.drawCircle(center, radius + 4, Paint()..color = Colors.white.withValues(alpha: 0.9)..style = PaintingStyle.stroke..strokeWidth = 6);
    canvas.drawCircle(center, 22, Paint()..color = Colors.white);
    canvas.drawCircle(center, 18, Paint()..color = _colors.first);
  }

  String _shortLabel(String text) {
    if (text.length <= 12) return text;
    return '${text.substring(0, 10)}…';
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) =>
      oldDelegate.rotation != rotation || oldDelegate.items != items || oldDelegate.style != style;
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawShadow(path, Colors.black26, 4, false);
    canvas.drawPath(path, Paint()..color = const Color(0xFF2D3436));
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
