import 'flavor_profile.dart';

class DishMatch {
  const DishMatch({
    required this.id,
    required this.name,
    required this.restaurantId,
    required this.restaurantName,
    required this.matchPct,
    required this.priceCents,
    this.imageUrl = '',
    this.emoji = '🍽',
    this.tags = const [],
    this.flavor,
    this.spice = 0,
    this.prepMinutes = 0,
    this.dietary = '',
    this.description = '',
  });

  final String id;
  final String name;
  final String restaurantId;
  final String restaurantName;
  final int matchPct;
  final int priceCents;
  final String imageUrl;
  final String emoji;
  final List<String> tags;
  final FlavorProfile? flavor;
  final int spice;
  final int prepMinutes;
  final String dietary;
  final String description;

  double get priceDollars => priceCents / 100.0;

  factory DishMatch.fromJson(Map<String, dynamic> json) {
    final tags = json['tags'];
    return DishMatch(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      restaurantId: json['restaurant_id'] as String? ?? '',
      restaurantName: json['restaurant_name'] as String? ?? '',
      matchPct: (json['match'] as num?)?.toInt() ?? 0,
      priceCents: (json['price_cents'] as num?)?.toInt() ?? 0,
      imageUrl: json['image_url'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '🍽',
      tags: tags is List
          ? tags.whereType<String>().toList(growable: false)
          : const [],
      flavor: json['flavor'] is Map<String, dynamic>
          ? FlavorProfile.fromJson(json['flavor'])
          : null,
      spice: (json['spice'] as num?)?.toInt() ?? 0,
      prepMinutes: (json['prep_minutes'] as num?)?.toInt() ?? 0,
      dietary: json['dietary'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }
}
