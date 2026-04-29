import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';

/// Section F.3 — error pill above auth forms. Slides down on appear.
class ErrorPill extends StatelessWidget {
  const ErrorPill({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedSwitcher(
      duration: AppMotion.durationBase,
      switchInCurve: AppMotion.curveStandard,
      transitionBuilder: (child, animation) {
        final offset = Tween<Offset>(
          begin: const Offset(0, -0.25),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: offset, child: child),
        );
      },
      child: (message == null || message!.isEmpty)
          ? const SizedBox.shrink()
          : Container(
              key: ValueKey(message),
              margin: const EdgeInsets.only(bottom: AppSpacing.lg),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: AppColors.redVibrant.withValues(alpha: 0.14),
                borderRadius: AppRadius.brPill,
                border: Border.all(
                  color: AppColors.redVibrant.withValues(alpha: 0.7),
                ),
              ),
              child: Text(
                message!,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: AppColors.redVibrantBright),
                textAlign: TextAlign.center,
              ),
            ),
    );
  }
}
