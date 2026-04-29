import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/ai_badge.dart';
import '../../../../core/widgets/back_arrow.dart';
import '../../../../core/widgets/savorar_header.dart';
import '../../../../core/widgets/taste_bar.dart';
import '../../data/models/ai_chat_message.dart';
import '../bloc/savor_ai_chat_bloc.dart';
import '../widgets/ai_composer.dart';
import '../widgets/ai_message_bubble.dart';
import '../widgets/retrieval_step_view.dart';
import '../widgets/suggestion_chip.dart';

class AiChatPage extends StatefulWidget {
  const AiChatPage({super.key, this.initialQuery});

  /// Optional first user turn — used by Voice Mode to hand off the
  /// final transcript when the user stops the mic.
  final String? initialQuery;

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    final q = widget.initialQuery?.trim() ?? '';
    if (q.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<SavorAiChatBloc>().add(SavorAiChatPromptSent(q));
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onSuggestion(String text) {
    context.read<SavorAiChatBloc>().add(SavorAiChatPromptSent(text));
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 100,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocConsumer<SavorAiChatBloc, SavorAiChatState>(
        listener: (_, __) => _scrollToBottom(),
        builder: (context, state) {
          return Column(
            children: [
              _Header(voiceLive: state.voiceLive),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: _MessagesList(
                    state: state,
                    controller: _scroll,
                    onSuggestion: _onSuggestion,
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: AiComposer(
                  onSend: (text) {
                    context
                        .read<SavorAiChatBloc>()
                        .add(SavorAiChatPromptSent(text));
                    _scrollToBottom();
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.voiceLive});
  final bool voiceLive;

  @override
  Widget build(BuildContext context) {
    return SavorarHeader(
      child: Row(
        children: [
          const BackArrow(),
          const SizedBox(width: 4),
          const AIBadge(size: 32),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Savor-AI',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      voiceLive ? 'Listening…' : 'Online · powered by RAG',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessagesList extends StatelessWidget {
  const _MessagesList({
    required this.state,
    required this.controller,
    required this.onSuggestion,
  });

  final SavorAiChatState state;
  final ScrollController controller;
  final ValueChanged<String> onSuggestion;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      itemCount: state.messages.length + (state.voiceLive ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, i) {
        if (state.voiceLive && i == state.messages.length) {
          return const _VoiceTranscriptBubble();
        }
        final msg = state.messages[i];
        if (msg.role == AiRole.user) return UserBubble(text: msg.content);
        return _AiResponseBubble(message: msg, onSuggestion: onSuggestion);
      },
    );
  }
}

class _AiResponseBubble extends StatelessWidget {
  const _AiResponseBubble({required this.message, required this.onSuggestion});
  final AiChatMessage message;
  final ValueChanged<String> onSuggestion;

  @override
  Widget build(BuildContext context) {
    return AiBubble(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (message.content.isNotEmpty)
            Text(
              message.content.replaceAll('**', ''),
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.text,
                height: 1.5,
              ),
            ),
          if (message.steps.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final s in message.steps)
                    RetrievalStepView(step: s),
                ],
              ),
            ),
          ],
          if (_hasTasteBars(message)) _TasteBars(),
          if (message.sources.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in message.sources)
                  SourceChip(kind: s.kind, name: s.name),
              ],
            ),
          ],
          if (message.matchCount > 0) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                onPressed: () => context.push(AppRoutes.savorAiResults),
                child: Text(
                  'See ${message.matchCount} matches →',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
          if (message.suggestions.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final sug in message.suggestions)
                  SuggestionChip(
                    label: sug,
                    onTap: () => onSuggestion(sug),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  bool _hasTasteBars(AiChatMessage message) =>
      message.content.contains('where are you on these');
}

class _TasteBars extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: const [
            TasteBar(label: '🌶 Spice', value: 7),
            TasteBar(label: '🥄 Richness', value: 4),
            TasteBar(label: '🍋 Acidity', value: 3),
            TasteBar(label: '🌾 Carb-heavy', value: 2),
          ],
        ),
      ),
    );
  }
}

class _VoiceTranscriptBubble extends StatelessWidget {
  const _VoiceTranscriptBubble();

  @override
  Widget build(BuildContext context) {
    final transcript = context.select<SavorAiChatBloc, String>(
        (b) => b.state.voiceTranscript);
    final text = transcript.isEmpty
        ? 'Maybe under fifteen dollars, with lime if possible…'
        : transcript;
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.4)),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'LIVE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final h in const [6.0, 12.0, 8.0, 14.0, 10.0, 6.0, 11.0])
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1),
                          child: Container(
                            width: 2,
                            height: h,
                            color: AppColors.primary,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '"$text"',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.text,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
