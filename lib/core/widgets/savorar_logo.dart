import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Savorar "infinity-of-dots" logo mark.
class SavorarLogo extends StatelessWidget {
  const SavorarLogo({super.key, this.size = 32, this.color = AppColors.primary});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.6,
      height: size,
      child: CustomPaint(painter: _LogoPainter(color)),
    );
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final w = size.width, h = size.height;
    const n = 18;
    for (var i = 0; i < n; i++) {
      final t = (i / n) * math.pi * 2;
      final x = w * 0.5 + math.cos(t) * (w * 0.35) * math.cos(t);
      final y = h * 0.5 + math.sin(t) * (h * 0.36);
      final r = 1.5 + math.sin(t).abs() * 2.5;
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LogoPainter old) => old.color != color;
}
