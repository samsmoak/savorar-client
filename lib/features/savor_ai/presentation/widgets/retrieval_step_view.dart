import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/ai_chat_message.dart';

class RetrievalStepView extends StatelessWidget {
  const RetrievalStepView({super.key, required this.step});
  final RetrievalStep step;

  @override
  Widget build(BuildContext context) {
    final done = step.status == RetrievalStatus.done;
    final active = step.status == RetrievalStatus.active;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? AppColors.primary : Colors.transparent,
              border: Border.all(
                color: done || active
                    ? AppColors.primary
                    : AppColors.text3,
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: done
                ? const Icon(Icons.check, color: Colors.white, size: 9)
                : (active
                    ? Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                        ),
                      )
                    : null),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              step.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: done ? AppColors.text2 : AppColors.text,
              ),
            ),
          ),
          if (step.sub != null) ...[
            const SizedBox(width: 6),
            Text(
              '· ${step.sub}',
              style: const TextStyle(fontSize: 11, color: AppColors.text3),
            ),
          ],
        ],
      ),
    );
  }
}
