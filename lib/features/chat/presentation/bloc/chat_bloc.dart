import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../data/models/chat_message.dart';
import '../../data/repositories/chat_repository.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();
  @override
  List<Object?> get props => const [];
}

class ChatMessageSent extends ChatEvent {
  const ChatMessageSent(this.text);
  final String text;
  @override
  List<Object?> get props => [text];
}

class ChatState extends Equatable {
  const ChatState({this.messages = const [], this.busy = false});

  final List<ChatMessage> messages;
  final bool busy;

  ChatState copyWith({List<ChatMessage>? messages, bool? busy}) =>
      ChatState(
        messages: messages ?? this.messages,
        busy: busy ?? this.busy,
      );

  @override
  List<Object?> get props => [messages.length, busy];
}

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc(this._repository) : super(const ChatState()) {
    on<ChatMessageSent>(_onSent);
  }

  final ChatRepository _repository;

  Future<void> _onSent(
    ChatMessageSent event,
    Emitter<ChatState> emit,
  ) async {
    final text = event.text.trim();
    if (text.isEmpty) return;
    final next = [
      ...state.messages,
      ChatMessage(role: ChatRole.user, content: text),
    ];
    emit(state.copyWith(messages: next, busy: true));
    try {
      final reply = await _repository.ask(next);
      emit(state.copyWith(
        messages: [
          ...next,
          ChatMessage(
            role: ChatRole.assistant,
            content: reply.reply,
            actions: reply.actions,
          ),
        ],
        busy: false,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        messages: [
          ...next,
          ChatMessage(
            role: ChatRole.assistant,
            content:
                'AI is unavailable right now (${e.message}). Try again in a moment.',
          ),
        ],
        busy: false,
      ));
    }
  }
}
