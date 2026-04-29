/// 6-axis flavor profile (0–10 each). Maps to the radar chart on dish detail.
class FlavorProfile {
  const FlavorProfile({
    this.umami = 0,
    this.sweet = 0,
    this.sour = 0,
    this.salty = 0,
    this.spicy = 0,
    this.rich = 0,
  });

  final double umami;
  final double sweet;
  final double sour;
  final double salty;
  final double spicy;
  final double rich;

  List<String> get axes =>
      const ['Umami', 'Sweet', 'Sour', 'Salty', 'Spicy', 'Rich'];
  List<double> get values => [umami, sweet, sour, salty, spicy, rich];

  factory FlavorProfile.fromJson(Map<String, dynamic> json) => FlavorProfile(
        umami: (json['umami'] as num?)?.toDouble() ?? 0,
        sweet: (json['sweet'] as num?)?.toDouble() ?? 0,
        sour: (json['sour'] as num?)?.toDouble() ?? 0,
        salty: (json['salty'] as num?)?.toDouble() ?? 0,
        spicy: (json['spicy'] as num?)?.toDouble() ?? 0,
        rich: (json['rich'] as num?)?.toDouble() ?? 0,
      );
}
