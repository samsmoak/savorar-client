class Craving {
  const Craving({
    required this.id,
    required this.title,
    required this.summary,
    required this.dateLabel,
    this.emoji = '🍽',
    this.matchPct,
    this.pinned = false,
  });

  final String id;
  final String title;
  final String summary;
  final String dateLabel;
  final String emoji;
  final int? matchPct;
  final bool pinned;
}
