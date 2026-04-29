import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_gradients.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';

/// Section F.6 — floating cart pill at the bottom-right.
class CartPill extends StatelessWidget {
  const CartPill({
    super.key,
    required this.itemCount,
    required this.subtotal,
    required this.onTap,
  });

  final int itemCount;
  final double subtotal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl2,
        vertical: AppSpacing.lg,
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            gradient: AppGradients.ctaRed,
            borderRadius: AppRadius.brPill,
            boxShadow: AppShadows.glowRed,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.shopping_bag_outlined,
                  color: AppColors.whitePure),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'View cart · $itemCount · \$${subtotal.toStringAsFixed(2)}',
                style: theme.textTheme.labelLarge
                    ?.copyWith(color: AppColors.whitePure),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
