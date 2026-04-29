import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_scaling.dart';

/// Empty-list / error placeholder per Implementation §2.16.
///
/// Centered illustration 120×120, title 18/700 mt 24, body 13/400
/// max-width 280, CTA 48 coral pill.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.iconWidget,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? message;
  final IconData icon;

  /// Optional custom illustration (e.g. an emoji [Text]); takes priority
  /// over [icon] when provided.
  final Widget? iconWidget;

  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scale = Scaling.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: scale.s(320)),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: scale.s(20)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: scale.s(120),
                height: scale.s(120),
                child: iconWidget ??
                    Icon(icon, size: scale.s(60), color: AppColors.text3),
              ),
              SizedBox(height: scale.s(24)),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: scale.fs(18),
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              if (message != null) ...[
                SizedBox(height: scale.s(8)),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: scale.s(280)),
                  child: Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: scale.fs(13),
                      color: AppColors.text3,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                SizedBox(height: scale.s(20)),
                SizedBox(
                  height: scale.s(48),
                  child: ElevatedButton(
                    onPressed: onAction,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(
                        horizontal: scale.s(22),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: Text(
                      actionLabel!,
                      style: TextStyle(
                        fontSize: scale.fs(13),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
