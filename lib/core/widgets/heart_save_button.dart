import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

/// Heart toggle with the spec's save bounce (Implementation §7).
///
/// Tapping flips [saved] optimistically (caller commits the network
/// write) and runs a 1 → 1.25 → 1 bounce over 280 ms, with the icon
/// morphing from outline to coral fill.
class HeartSaveButton extends StatefulWidget {
  const HeartSaveButton({
    super.key,
    required this.saved,
    required this.onChanged,
    this.size = 24,
    this.color,
    this.savedColor,
  });

  final bool saved;
  final ValueChanged<bool> onChanged;
  final double size;
  final Color? color;
  final Color? savedColor;

  @override
  State<HeartSaveButton> createState() => _HeartSaveButtonState();
}

class _HeartSaveButtonState extends State<HeartSaveButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AppMotion.heartSave,
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.25)
            .chain(CurveTween(curve: AppMotion.curveStandard)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.25, end: 1.0)
            .chain(CurveTween(curve: AppMotion.curveStandard)),
        weight: 50,
      ),
    ]).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onTap() {
    final next = !widget.saved;
    widget.onChanged(next);
    _ctrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final saved = widget.saved;
    return Semantics(
      label: saved ? 'Remove from favorites' : 'Save to favorites',
      button: true,
      child: GestureDetector(
        onTap: _onTap,
        behavior: HitTestBehavior.opaque,
        child: ScaleTransition(
          scale: _scale,
          child: Icon(
            saved ? Icons.favorite : Icons.favorite_border,
            size: widget.size,
            color: saved
                ? (widget.savedColor ?? AppColors.primary)
                : (widget.color ?? AppColors.text),
          ),
        ),
      ),
    );
  }
}
