import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class MatchPill extends StatelessWidget {
  const MatchPill({super.key, required this.pct});
  final int pct;

  @override
  Widget build(BuildContext context) {
    final color = pct >= 90
        ? AppColors.successGreen
        : pct >= 75
            ? AppColors.primary
            : const Color(0xFFF6A26B);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 4),
          Text(
            '$pct%',
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
