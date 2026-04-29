enum AiRole { user, assistant }

enum RetrievalStatus { pending, active, done }

class RetrievalStep {
  const RetrievalStep({
    required this.id,
    required this.label,
    this.sub,
    this.status = RetrievalStatus.pending,
  });
  final String id;
  final String label;
  final String? sub;
  final RetrievalStatus status;
}

class AiSource {
  const AiSource({required this.kind, required this.name});
  final String kind; // menu, review, restaurant, taste
  final String name;
}

class AiChatMessage {
  const AiChatMessage({
    required this.role,
    required this.content,
    this.steps = const [],
    this.sources = const [],
    this.suggestions = const [],
    this.matchCount = 0,
    this.voiceLive = false,
  });

  final AiRole role;
  final String content;
  final List<RetrievalStep> steps;
  final List<AiSource> sources;
  final List<String> suggestions;
  final int matchCount;
  final bool voiceLive;
}
