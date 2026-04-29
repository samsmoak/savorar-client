import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/match_pill.dart';
import '../../data/models/craving.dart';
import '../bloc/cravings_bloc.dart';
import '../bloc/savor_ai_chat_bloc.dart';

class CravingsHistoryPage extends StatefulWidget {
  const CravingsHistoryPage({super.key});

  @override
  State<CravingsHistoryPage> createState() => _CravingsHistoryPageState();
}

class _CravingsHistoryPageState extends State<CravingsHistoryPage> {
  @override
  void initState() {
    super.initState();
    context.read<CravingsBloc>().add(const CravingsLoadRequested());
  }

  void _open(Craving c) {
    context
        .read<SavorAiChatBloc>()
        .add(const SavorAiChatCleared());
    context.read<SavorAiChatBloc>().add(SavorAiChatPromptSent(c.title));
    context.push(AppRoutes.savorAiChat);
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocBuilder<CravingsBloc, CravingsState>(
        builder: (context, state) {
          final pinned =
              state.items.where((c) => c.pinned).toList(growable: false);
          final recent = state.items
              .where((c) => !c.pinned)
              .toList(growable: false);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16, topInset + 14, 16, 6),
                child: const Text('Your cravings',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      )),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Text(
                    "Savor-AI remembers what you've asked for",
                    style: TextStyle(fontSize: 12, color: AppColors.text3),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.search,
                            color: AppColors.text3, size: 16),
                        SizedBox(width: 8),
                        Text('Search past cravings…',
                            style: TextStyle(
                                fontSize: 13, color: AppColors.text3)),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      if (pinned.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Icon(Icons.push_pin,
                                  size: 12, color: AppColors.text4),
                              SizedBox(width: 6),
                              Text('PINNED',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.text4,
                                    letterSpacing: 1,
                                  )),
                            ],
                          ),
                        ),
                        for (final c in pinned)
                          _Row(
                            craving: c,
                            onTap: () => _open(c),
                            onLongPress: () => context
                                .read<CravingsBloc>()
                                .add(CravingsPinToggled(c.id, false)),
                          ),
                      ],
                      const Padding(
                        padding: EdgeInsets.fromLTRB(0, 18, 0, 10),
                        child: Text('RECENT',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text4,
                              letterSpacing: 1,
                            )),
                      ),
                      for (final c in recent)
                        _Row(
                          craving: c,
                          onTap: () => _open(c),
                          onLongPress: () => context
                              .read<CravingsBloc>()
                              .add(CravingsPinToggled(c.id, true)),
                        ),
                      const SizedBox(height: 14),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          side: const BorderSide(
                              color: AppColors.primary, width: 1.5),
                        ),
                        onPressed: () {
                          context
                              .read<SavorAiChatBloc>()
                              .add(const SavorAiChatCleared());
                          context.push(AppRoutes.savorAi);
                        },
                        child: const Text(
                          '＋ Start a new craving',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.craving,
    required this.onTap,
    required this.onLongPress,
  });
  final Craving craving;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.hairline)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface,
              ),
              alignment: Alignment.center,
              child: Text(craving.emoji,
                  style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          craving.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text),
                        ),
                      ),
                      if (craving.matchPct != null) ...[
                        const SizedBox(width: 6),
                        MatchPill(pct: craving.matchPct!),
                      ],
                    ],
                  ),
                  Text(craving.summary,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.text3)),
                  Text(craving.dateLabel,
                      style: const TextStyle(
                          fontSize: 10, color: AppColors.text4)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.text3),
          ],
        ),
      ),
    );
  }
}
