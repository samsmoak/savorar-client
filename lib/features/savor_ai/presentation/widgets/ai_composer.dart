import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../bloc/savor_ai_chat_bloc.dart';

/// Bottom composer for Savor-AI screens.
/// Layout: text field on top, then a row of [+ attach] [mic] (left) and
/// [send] (right) below.
class AiComposer extends StatefulWidget {
  const AiComposer({super.key, required this.onSend});
  final ValueChanged<String> onSend;

  @override
  State<AiComposer> createState() => _AiComposerState();
}

class _AiComposerState extends State<AiComposer> {
  final _ctrl = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() {
      final has = _ctrl.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _send() {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;
    widget.onSend(t);
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<SavorAiChatBloc>();
    final voiceLive = bloc.state.voiceLive;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bg,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Text input row
              ConstrainedBox(
                constraints:
                    const BoxConstraints(minHeight: 36, maxHeight: 140),
                child: TextField(
                  controller: _ctrl,
                  minLines: 1,
                  maxLines: 5,
                  textInputAction: TextInputAction.newline,
                  cursorColor: AppColors.primary,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.text,
                    height: 1.4,
                  ),
                  decoration: InputDecoration(
                    hintText: voiceLive
                        ? 'Listening… tap mic to stop'
                        : 'Describe what you’re craving…',
                    hintStyle: TextStyle(
                      fontSize: 15,
                      color: voiceLive
                          ? AppColors.primary
                          : AppColors.text3,
                    ),
                    border: InputBorder.none,
                    isCollapsed: true,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Action row: attach + mic on the left, send on the right
              Row(
                children: [
                  _RoundButton(
                    icon: Icons.add,
                    color: AppColors.text3,
                    background: AppColors.surface2,
                    onTap: () {},
                  ),
                  const SizedBox(width: 8),
                  _MicButton(active: voiceLive),
                  const Spacer(),
                  _SendButton(
                    enabled: _hasText || voiceLive,
                    onTap: _send,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.color,
    required this.background,
    required this.onTap,
  });
  final IconData icon;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: background,
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}

class _MicButton extends StatelessWidget {
  const _MicButton({required this.active});
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Voice mode',
      button: true,
      child: GestureDetector(
        // Tap or long-press → opens A4 Voice Mode (Implementation §3.3).
        onTap: () => context.push(AppRoutes.savorAiVoice),
        onLongPress: () => context.push(AppRoutes.savorAiVoice),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? AppColors.primary2 : AppColors.surface2,
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.primary2.withValues(alpha: 0.5),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.mic,
            color: active ? Colors.white : AppColors.text,
            size: 18,
          ),
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({required this.enabled, required this.onTap});
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: enabled
              ? const RadialGradient(
                  colors: [
                    Color(0xFFF8A08A),
                    Color(0xFFF06B62),
                    Color(0xFFC63E35),
                  ],
                  stops: [0.0, 0.4, 1.0],
                )
              : null,
          color: enabled ? null : AppColors.surface2,
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Icon(
          Icons.arrow_upward_rounded,
          color: enabled ? Colors.white : AppColors.text3,
          size: 20,
        ),
      ),
    );
  }
}
