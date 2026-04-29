import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Horizontal `value/max` bar used in AI chat (taste check) and profile.
class TasteBar extends StatelessWidget {
  const TasteBar({
    super.key,
    required this.label,
    required this.value,
    this.max = 10,
    this.color = AppColors.primary,
  });

  final String label;
  final double value;
  final int max;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: AppColors.text2),
                ),
              ),
              Text(
                '${value.toStringAsFixed(0)}/$max',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.text3,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(2),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (value / max).clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
