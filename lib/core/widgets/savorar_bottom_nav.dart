import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_scaling.dart';

/// Bottom navigation per Implementation §0.5.
///
/// Compact-M base height 72 + safe-area, 4 tabs, top hairline border,
/// active item shows a 22-wide pill above its icon and switches label
/// from 12/500 to 12/600 in coral.
class SavorarBottomNav extends StatelessWidget {
  const SavorarBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<SavorarNavItem> items;

  @override
  Widget build(BuildContext context) {
    final scale = Scaling.of(context);
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bg,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: scale.s(72),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavTab(
                    item: items[i],
                    selected: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class SavorarNavItem {
  const SavorarNavItem({required this.icon, required this.label});
  final IconData icon;
  final String label;
}

class _NavTab extends StatelessWidget {
  const _NavTab(
      {required this.item, required this.selected, required this.onTap});

  final SavorarNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scale = Scaling.of(context);
    final color = selected ? AppColors.primary : AppColors.text3;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            height: scale.s(4),
            width: selected ? scale.s(22) : 0,
            margin: EdgeInsets.only(bottom: scale.s(4)),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Icon(item.icon, color: color, size: scale.s(22)),
          SizedBox(height: scale.s(4)),
          Text(
            item.label,
            style: TextStyle(
              color: color,
              fontSize: scale.fs(12),
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
