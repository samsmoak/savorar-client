import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Header that extends behind the system status bar so the bg color flows
/// continuously up to the area where the time/battery icons live.
///
/// Place this at the TOP of a Scaffold body (no top SafeArea wrapping it):
/// the header pads its own content down by `MediaQuery.padding.top` so the
/// row sits below the status bar while the colored background bleeds up.
class SavorarHeader extends StatelessWidget {
  const SavorarHeader({
    super.key,
    required this.child,
    this.background = AppColors.bg,
    this.bottomBorder = true,
    this.horizontalPadding = 12,
    this.verticalPadding = 12,
  });

  final Widget child;
  final Color background;
  final bool bottomBorder;
  final double horizontalPadding;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return Container(
      decoration: BoxDecoration(
        color: background,
        border: bottomBorder
            ? const Border(bottom: BorderSide(color: AppColors.hairline))
            : null,
      ),
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        topInset + verticalPadding,
        horizontalPadding,
        verticalPadding,
      ),
      child: child,
    );
  }
}
