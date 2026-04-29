import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/ai_chat_message.dart';
import '../../data/repositories/savor_ai_repository.dart';

abstract class SavorAiChatEvent extends Equatable {
  const SavorAiChatEvent();
  @override
  List<Object?> get props => const [];
}

class SavorAiChatPromptSent extends SavorAiChatEvent {
  const SavorAiChatPromptSent(this.text);
  final String text;
  @override
  List<Object?> get props => [text];
}

class SavorAiChatVoiceLiveToggled extends SavorAiChatEvent {
  const SavorAiChatVoiceLiveToggled({this.transcript = ''});
  final String transcript;
  @override
  List<Object?> get props => [transcript];
}

class SavorAiChatCleared extends SavorAiChatEvent {
  const SavorAiChatCleared();
}

class SavorAiChatState extends Equatable {
  const SavorAiChatState({
    this.messages = const [],
    this.busy = false,
    this.matchCount = 0,
    this.voiceLive = false,
    this.voiceTranscript = '',
  });

  final List<AiChatMessage> messages;
  final bool busy;
  final int matchCount;
  final bool voiceLive;
  final String voiceTranscript;

  SavorAiChatState copyWith({
    List<AiChatMessage>? messages,
    bool? busy,
    int? matchCount,
    bool? voiceLive,
    String? voiceTranscript,
  }) =>
      SavorAiChatState(
        messages: messages ?? this.messages,
        busy: busy ?? this.busy,
        matchCount: matchCount ?? this.matchCount,
        voiceLive: voiceLive ?? this.voiceLive,
        voiceTranscript: voiceTranscript ?? this.voiceTranscript,
      );

  @override
  List<Object?> get props =>
      [messages.length, busy, matchCount, voiceLive, voiceTranscript];
}

class SavorAiChatBloc extends Bloc<SavorAiChatEvent, SavorAiChatState> {
  SavorAiChatBloc(this._repo) : super(const SavorAiChatState()) {
    on<SavorAiChatPromptSent>(_send);
    on<SavorAiChatVoiceLiveToggled>(_voice);
    on<SavorAiChatCleared>((_, emit) => emit(const SavorAiChatState()));
  }

  final SavorAiRepository _repo;

  Future<void> _send(
    SavorAiChatPromptSent event,
    Emitter<SavorAiChatState> emit,
  ) async {
    final updated = [
      ...state.messages,
      AiChatMessage(role: AiRole.user, content: event.text),
    ];
    emit(state.copyWith(messages: updated, busy: true));

    await emit.forEach<AiChatMessage>(
      _repo.chat(event.text),
      onData: (msg) {
        final list = [...state.messages, msg];
        return state.copyWith(
          messages: list,
          matchCount: msg.matchCount > 0 ? msg.matchCount : state.matchCount,
        );
      },
    );
    emit(state.copyWith(busy: false));
  }

  void _voice(
    SavorAiChatVoiceLiveToggled event,
    Emitter<SavorAiChatState> emit,
  ) {
    emit(state.copyWith(
      voiceLive: !state.voiceLive,
      voiceTranscript: event.transcript,
    ));
  }
}
