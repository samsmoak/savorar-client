import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

/// Frosted-glass surface used on bottom sheets, item-detail overlays and the
/// AI chat composer (spec E.8). Stacks a `BackdropFilter` blur behind the
/// child with a subtle outline.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.borderRadius = AppRadius.brLg,
    this.blurSigma = 20,
    this.tint,
    this.outlineColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final double blurSigma;
  final Color? tint;
  final Color? outlineColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          decoration: BoxDecoration(
            color: tint ?? AppColors.surfaceElevated.withValues(alpha: 0.55),
            borderRadius: borderRadius,
            border: Border.all(
              color:
                  outlineColor ?? AppColors.outline.withValues(alpha: 0.4),
              width: 1,
            ),
          ),
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
