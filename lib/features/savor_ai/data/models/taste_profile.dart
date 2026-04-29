class TasteProfile {
  const TasteProfile({
    this.spice = 5,
    this.dietary = const [],
    this.cuisines = const [],
    this.allergens = const [],
  });

  final int spice; // 0..10
  final List<String> dietary;
  final List<String> cuisines;
  final List<String> allergens;

  TasteProfile copyWith({
    int? spice,
    List<String>? dietary,
    List<String>? cuisines,
    List<String>? allergens,
  }) =>
      TasteProfile(
        spice: spice ?? this.spice,
        dietary: dietary ?? this.dietary,
        cuisines: cuisines ?? this.cuisines,
        allergens: allergens ?? this.allergens,
      );

  factory TasteProfile.fromJson(Map<String, dynamic> json) => TasteProfile(
        spice: (json['spice'] as num?)?.toInt() ?? 5,
        dietary: _stringList(json['dietary']),
        cuisines: _stringList(json['cuisines']),
        allergens: _stringList(json['allergens']),
      );

  Map<String, dynamic> toJson() => {
        'spice': spice,
        'dietary': dietary,
        'cuisines': cuisines,
        'allergens': allergens,
      };

  static List<String> _stringList(dynamic raw) {
    if (raw is List) {
      return raw.whereType<String>().toList(growable: false);
    }
    return const [];
  }
}
