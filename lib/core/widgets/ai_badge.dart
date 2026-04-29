import 'package:flutter/material.dart';

/// Coral-glow orb used as the Savor-AI avatar in headers, message bubbles,
/// and the empty-state hero. Matches the design's `AIBadge` component.
class AIBadge extends StatelessWidget {
  const AIBadge({super.key, this.size = 32, this.glow = true});

  final double size;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.4, -0.4),
          radius: 0.9,
          colors: [
            Color(0xFFF8A08A),
            Color(0xFFF06B62),
            Color(0xFFC63E35),
          ],
          stops: [0.0, 0.4, 1.0],
        ),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: const Color(0xFFF06B62).withValues(alpha: 0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
        border: Border.all(color: const Color(0x14FFFFFF), width: 1),
      ),
      // Specular highlight
      child: Stack(
        children: [
          Positioned(
            left: size * 0.2,
            top: size * 0.15,
            width: size * 0.4,
            height: size * 0.4,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
