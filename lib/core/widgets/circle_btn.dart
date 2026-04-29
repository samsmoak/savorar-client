import 'package:flutter/material.dart';

/// 36×36 translucent black circle, used over hero images for back/search/heart.
class CircleBtn extends StatelessWidget {
  const CircleBtn({
    super.key,
    required this.child,
    this.onTap,
    this.size = 36,
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color ?? Colors.black.withValues(alpha: 0.5),
        ),
        alignment: Alignment.center,
        child: IconTheme(
          data: const IconThemeData(color: Colors.white, size: 18),
          child: child,
        ),
      ),
    );
  }
}
