import '../models/chat_message.dart';
import '../sources/chat_remote_data_source.dart';

class ChatRepository {
  ChatRepository(this._remote);
  final ChatRemoteDataSource _remote;

  Future<AssistantReply> ask(List<ChatMessage> history) =>
      _remote.sendMessages(history);
}
