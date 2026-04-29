import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_scaling.dart';

/// Selectable pill chip per Implementation §0.5.
///
/// Default base: height 30, padding 0 12, radius 999, font 12/600.
/// Selected: bg [AppColors.primary] / white text.
/// Unselected: bg [AppColors.surface2] / [AppColors.text2].
///
/// Pass [outlined] true for the suggestion-chip variant
/// (transparent bg, 1px coral border, coral text).
class AuChip extends StatelessWidget {
  const AuChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.leading,
    this.outlined = false,
    this.height,
    this.padding,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? leading;
  final bool outlined;

  /// Override default height (30 base px, scaled).
  final double? height;

  /// Override default horizontal padding (12 base px, scaled).
  final double? padding;

  @override
  Widget build(BuildContext context) {
    final scale = Scaling.of(context);
    final h = scale.s(height ?? 30);
    final hp = scale.s(padding ?? 12);

    final Color bg;
    final Color fg;
    final Border? border;
    if (outlined) {
      bg = Colors.transparent;
      fg = AppColors.primary;
      border = Border.all(color: AppColors.primary);
    } else if (selected) {
      bg = AppColors.primary;
      fg = Colors.white;
      border = null;
    } else {
      bg = AppColors.surface2;
      fg = AppColors.text2;
      border = null;
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: h,
        padding: EdgeInsets.symmetric(horizontal: hp),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: border,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              leading!,
              SizedBox(width: scale.s(6)),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: scale.fs(12),
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
