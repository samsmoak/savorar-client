class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.iconEmoji,
    required this.read,
    required this.createdAt,
    this.color,
    this.deepLink,
  });

  final String id;
  final String kind;
  final String title;
  final String body;
  final String iconEmoji;
  final bool read;
  final DateTime createdAt;
  final String? color;
  final String? deepLink;

  static String _emojiForKind(String kind) => switch (kind) {
        'order_update' => '🛵',
        'promo' => '🎁',
        'ai_tip' => '🤖',
        _ => '🔔',
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final rawEmoji = json['icon_emoji'] as String?;
    final kind = json['kind'] as String? ?? 'system';
    return AppNotification(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      kind: kind,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      iconEmoji: (rawEmoji != null && rawEmoji.isNotEmpty)
          ? rawEmoji
          : _emojiForKind(kind),
      read: json['read'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      color: json['color'] as String?,
      deepLink: json['deep_link'] as String?,
    );
  }
}
