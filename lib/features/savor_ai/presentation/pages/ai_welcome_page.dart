import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/ai_badge.dart';
import '../../../../core/widgets/back_arrow.dart';
import '../../../../core/widgets/savorar_header.dart';
import '../bloc/savor_ai_chat_bloc.dart';
import '../widgets/ai_composer.dart';

class AiWelcomePage extends StatelessWidget {
  const AiWelcomePage({super.key});

  static const _samples = [
    _Sample('🥶', 'Cold and refreshing for a hot afternoon'),
    _Sample('🥵', 'Spicy enough to make me sweat, under \$15'),
    _Sample('🍽', 'Comfort food for after a long day'),
    _Sample('🥗', 'Light, citrusy, mostly veg'),
    _Sample('🍷', 'Something rich to pair with red wine'),
  ];

  void _start(BuildContext context, String text) {
    context.read<SavorAiChatBloc>().add(SavorAiChatPromptSent(text));
    context.push(AppRoutes.savorAiChat);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          const _Header(),
          Expanded(
            child: SafeArea(
              top: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                children: [
                  Center(
                    child: Column(
                      children: [
                        SizedBox(
                          width: 80,
                          height: 80,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.primary
                                      .withValues(alpha: 0.4),
                                ),
                              ),
                              const AIBadge(size: 64),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'What are you craving?',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'Describe a flavor or mood. I\'ll search 412 dishes nearby.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.text3,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'HOW IT WORKS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text4,
                            letterSpacing: 1,
                          ),
                        ),
                        SizedBox(height: 10),
                        _Step(
                          n: 1,
                          title: 'Tell me what you want',
                          sub: 'Plain language. Type or speak.',
                        ),
                        Divider(height: 16, color: AppColors.hairline),
                        _Step(
                          n: 2,
                          title: 'I clarify your taste',
                          sub: 'Spice, richness, texture, budget.',
                        ),
                        Divider(height: 16, color: AppColors.hairline),
                        _Step(
                          n: 3,
                          title: 'Search & rank',
                          sub: 'Vector match across menus + reviews.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'TRY ONE OF THESE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text4,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final s in _samples) ...[
                    InkWell(
                      onTap: () => _start(context, s.text),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Text(s.emoji,
                                style: const TextStyle(fontSize: 22)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(s.text,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.text)),
                            ),
                            const Icon(Icons.chevron_right,
                                color: AppColors.text3),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          AiComposer(
            onSend: (text) => _start(context, text),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) {
    return const SavorarHeader(
      child: Row(
        children: [
          BackArrow(),
          SizedBox(width: 4),
          AIBadge(size: 32),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Savor-AI',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    )),
                Text('New conversation',
                    style: TextStyle(
                        fontSize: 11, color: AppColors.text3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.n, required this.title, required this.sub});
  final int n;
  final String title, sub;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary,
          ),
          alignment: Alignment.center,
          child: Text('$n',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              )),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  )),
              Text(sub,
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.text3, height: 1.3)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Sample {
  const _Sample(this.emoji, this.text);
  final String emoji, text;
}
