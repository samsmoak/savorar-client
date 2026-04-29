import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// 6-axis radar chart used on the dish detail screen. Values 0–10.
class FlavorRadar extends StatelessWidget {
  const FlavorRadar({
    super.key,
    required this.axes,
    required this.values,
    this.color = AppColors.primary,
    this.size = 220,
  }) : assert(axes.length == values.length);

  final List<String> axes;
  final List<double> values;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RadarPainter(axes: axes, values: values, color: color),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({required this.axes, required this.values, required this.color});

  final List<String> axes;
  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 30;
    final n = axes.length;

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (final scale in [0.33, 0.66, 1.0]) {
      final ringPath = Path();
      for (var i = 0; i < n; i++) {
        final a = -math.pi / 2 + (i / n) * math.pi * 2;
        final p = center + Offset(math.cos(a), math.sin(a)) * r * scale;
        if (i == 0) {
          ringPath.moveTo(p.dx, p.dy);
        } else {
          ringPath.lineTo(p.dx, p.dy);
        }
      }
      ringPath.close();
      canvas.drawPath(ringPath, ringPaint);
    }

    final spokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1;
    for (var i = 0; i < n; i++) {
      final a = -math.pi / 2 + (i / n) * math.pi * 2;
      canvas.drawLine(center, center + Offset(math.cos(a), math.sin(a)) * r,
          spokePaint);
    }

    final fillPath = Path();
    final pts = <Offset>[];
    for (var i = 0; i < n; i++) {
      final v = values[i].clamp(0, 10) / 10.0;
      final a = -math.pi / 2 + (i / n) * math.pi * 2;
      final p = center + Offset(math.cos(a), math.sin(a)) * r * v;
      pts.add(p);
      if (i == 0) {
        fillPath.moveTo(p.dx, p.dy);
      } else {
        fillPath.lineTo(p.dx, p.dy);
      }
    }
    fillPath.close();
    canvas.drawPath(
      fillPath,
      Paint()..color = color.withValues(alpha: 0.3)..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      fillPath,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final dotPaint = Paint()..color = color..style = PaintingStyle.fill;
    for (final p in pts) {
      canvas.drawCircle(p, 3.5, dotPaint);
    }

    for (var i = 0; i < n; i++) {
      final a = -math.pi / 2 + (i / n) * math.pi * 2;
      final lp = center + Offset(math.cos(a), math.sin(a)) * (r + 18);
      final tp = TextPainter(
        text: TextSpan(
          text: axes[i],
          style: const TextStyle(
            color: AppColors.text3,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout();
      tp.paint(canvas, lp - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) =>
      old.values != values || old.axes != axes || old.color != color;
}
