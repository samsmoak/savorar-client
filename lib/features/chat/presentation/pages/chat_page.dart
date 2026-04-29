import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_gradients.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/glass_card.dart';
import '../bloc/chat_bloc.dart';
import '../widgets/message_bubble.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    context.read<ChatBloc>().add(ChatMessageSent(text));
    _controller.clear();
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
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Savorar AI')),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Subtle radial gradient with electricBlue tint in the top-right.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.7, -0.7),
                radius: 1.2,
                colors: [
                  AppColors.electricBlue.withValues(alpha: 0.05),
                  AppColors.navyDeep,
                ],
              ),
            ),
          ),
          Column(
            children: [
              Expanded(
                child: BlocBuilder<ChatBloc, ChatState>(
                  builder: (context, state) {
                    if (state.messages.isEmpty) {
                      return _SuggestionsView(
                        onSuggestionTap: (s) {
                          _controller.text = s;
                          _send();
                        },
                      );
                    }
                    return ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      itemCount: state.messages.length,
                      itemBuilder: (_, i) => MessageBubble(
                        message: state.messages[i],
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                top: false,
                child: BlocBuilder<ChatBloc, ChatState>(
                  buildWhen: (a, b) => a.busy != b.busy,
                  builder: (context, state) {
                    return Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        borderRadius: AppRadius.brPill,
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                style: theme.textTheme.bodyLarge,
                                cursorColor: AppColors.redVibrant,
                                onSubmitted: (_) => _send(),
                                decoration: const InputDecoration(
                                  hintText: 'Ask Savorar…',
                                  border: InputBorder.none,
                                  filled: false,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: state.busy ? null : _send,
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: AppGradients.ctaRed,
                                ),
                                alignment: Alignment.center,
                                child: state.busy
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          color: AppColors.whitePure,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.arrow_upward,
                                        color: AppColors.whitePure,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SuggestionsView extends StatelessWidget {
  const _SuggestionsView({required this.onSuggestionTap});
  final ValueChanged<String> onSuggestionTap;

  static const _suggestions = [
    'Spicy thai under 30 min',
    'Date-night sushi',
    'Healthy bowls under \$20',
    'Best burgers near me',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text('How can I help today?',
              style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final s in _suggestions)
                GestureDetector(
                  onTap: () => onSuggestionTap(s),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: AppRadius.brPill,
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Text(s, style: theme.textTheme.labelMedium),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
