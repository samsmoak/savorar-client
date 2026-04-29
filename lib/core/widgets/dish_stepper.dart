import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// `−  qty  +` stepper used on dish cards, the cart, and customize sheets.
class DishStepper extends StatelessWidget {
  const DishStepper({
    super.key,
    required this.qty,
    this.onIncrement,
    this.onDecrement,
    this.large = false,
    this.style = DishStepperStyle.outlined,
  });

  final int qty;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final bool large;
  final DishStepperStyle style;

  @override
  Widget build(BuildContext context) {
    final h = large ? 48.0 : 30.0;
    final filled = style == DishStepperStyle.filled;

    final bg = filled ? AppColors.primary : Colors.transparent;
    final border = filled
        ? null
        : Border.all(
            color: style == DishStepperStyle.outlined
                ? AppColors.primary
                : AppColors.hairline,
            width: 1.5,
          );
    final fg = filled ? Colors.white : AppColors.primary;
    final txt = filled ? Colors.white : AppColors.text;

    return Container(
      height: h,
      decoration: BoxDecoration(
        color: bg,
        border: border,
        borderRadius: BorderRadius.circular(large ? 12 : 999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperBtn(icon: Icons.remove, color: fg, size: h, onTap: onDecrement),
          SizedBox(
            width: large ? 26 : 22,
            child: Text(
              '$qty',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: large ? 16 : 13,
                fontWeight: FontWeight.w800,
                color: txt,
              ),
            ),
          ),
          _StepperBtn(icon: Icons.add, color: fg, size: h, onTap: onIncrement),
        ],
      ),
    );
  }
}

enum DishStepperStyle { outlined, filled, ghost }

class _StepperBtn extends StatelessWidget {
  const _StepperBtn(
      {required this.icon, required this.color, required this.size, this.onTap});
  final IconData icon;
  final Color color;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(size / 2),
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(icon, size: size > 35 ? 22 : 16, color: color),
      ),
    );
  }
}
