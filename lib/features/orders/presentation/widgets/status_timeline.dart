import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/models/order.dart';

/// Section F.8 — vertical status timeline. Active step pulses.
class StatusTimeline extends StatefulWidget {
  const StatusTimeline({
    super.key,
    required this.status,
    required this.isDelivery,
  });

  final OrderStatus status;
  final bool isDelivery;

  @override
  State<StatusTimeline> createState() => _StatusTimelineState();
}

class _StatusTimelineState extends State<StatusTimeline>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  List<_TimelineStep> get _steps {
    final terminal = widget.isDelivery ? 'Delivered' : 'Picked up';
    return [
      const _TimelineStep('Received', OrderStatus.newOrder),
      const _TimelineStep('Preparing', OrderStatus.preparing),
      const _TimelineStep('Ready', OrderStatus.ready),
      _TimelineStep(terminal,
          widget.isDelivery ? OrderStatus.delivered : OrderStatus.completed),
    ];
  }

  int get _activeIndex {
    final steps = _steps;
    final idx = steps.indexWhere((s) => s.value == widget.status);
    if (idx < 0) {
      // Cancelled or unknown — show all as future.
      return -1;
    }
    return idx;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final steps = _steps;
    final active = _activeIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    AnimatedBuilder(
                      animation: _pulse,
                      builder: (_, __) {
                        final isCurrent = i == active;
                        final isPast = i < active;
                        final scale =
                            isCurrent ? 1.0 + (_pulse.value * 0.15) : 1.0;
                        return Transform.scale(
                          scale: scale,
                          child: Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: (isCurrent || isPast)
                                  ? AppColors.redVibrant
                                  : Colors.transparent,
                              border: Border.all(
                                color: (isCurrent || isPast)
                                    ? AppColors.redVibrant
                                    : AppColors.outline,
                                width: 2,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    if (i < steps.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: i < active
                              ? AppColors.redVibrant
                              : AppColors.outline,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: AnimatedDefaultTextStyle(
                      duration: AppMotion.durationBase,
                      style: (i <= active
                              ? theme.textTheme.titleMedium
                              : theme.textTheme.bodyLarge)!
                          .copyWith(
                        color: i <= active
                            ? AppColors.textPrimary
                            : AppColors.textHint,
                      ),
                      child: Text(steps[i].label),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TimelineStep {
  const _TimelineStep(this.label, this.value);
  final String label;
  final OrderStatus value;
}
