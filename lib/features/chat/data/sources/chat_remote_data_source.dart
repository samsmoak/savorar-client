import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exceptions.dart';
import '../models/chat_message.dart';

class AssistantReply {
  const AssistantReply({required this.reply, this.actions = const []});
  const AssistantReply.unavailable()
      : reply = 'AI is unavailable right now — please try again later.',
        actions = const [];

  final String reply;
  final List<ChatAction> actions;
}

/// Hits `POST /api/ai/chat`. The backend swallows LLM errors and returns a
/// deterministic fallback reply when LLM_API_KEY is unset, so the only paths
/// that reach here as exceptions are 404 (route mounting issue) or 5xx
/// (infrastructure). Both degrade to a fixed assistant reply so the UI
/// never surfaces a server error for missing AI.
class ChatRemoteDataSource {
  ChatRemoteDataSource(this._client);
  final ApiClient _client;

  Future<AssistantReply> sendMessages(List<ChatMessage> history) async {
    try {
      final res = await _client.post<Map<String, dynamic>>(
        ApiEndpoints.aiChat,
        data: {
          'messages': history
              .map((m) => {
                    'role': m.role == ChatRole.user ? 'user' : 'assistant',
                    'content': m.content,
                  })
              .toList(growable: false),
        },
      );
      final body = res.data ?? const <String, dynamic>{};
      final reply = body['reply'] as String? ?? 'No reply.';
      final actionsRaw = body['actions'];
      final actions = actionsRaw is List
          ? actionsRaw
              .whereType<Map<String, dynamic>>()
              .map(ChatAction.fromJson)
              .toList(growable: false)
          : const <ChatAction>[];
      return AssistantReply(reply: reply, actions: actions);
    } on NotFoundException {
      return const AssistantReply.unavailable();
    } on ServerException {
      return const AssistantReply.unavailable();
    }
  }
}
