import '../../../restaurant/data/models/restaurant.dart';

enum ChatRole { user, assistant }

/// An optional inline action returned by the assistant. The only type used
/// in v1 is `search` — its payload includes a list of restaurants the
/// assistant suggests.
class ChatAction {
  const ChatAction({
    required this.type,
    this.query,
    this.restaurants = const [],
  });

  final String type;
  final String? query;
  final List<Restaurant> restaurants;

  factory ChatAction.fromJson(Map<String, dynamic> json) {
    final payload = json['payload'];
    final restaurants = payload is Map<String, dynamic>
        ? payload['restaurants']
        : null;
    final list = restaurants is List
        ? restaurants
            .whereType<Map<String, dynamic>>()
            .map(Restaurant.fromJson)
            .toList(growable: false)
        : <Restaurant>[];
    return ChatAction(
      type: json['type'] as String? ?? '',
      query: payload is Map<String, dynamic>
          ? payload['query'] as String?
          : null,
      restaurants: list,
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.content,
    this.actions = const [],
  });

  final ChatRole role;
  final String content;
  final List<ChatAction> actions;
}
