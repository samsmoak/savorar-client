class OpeningHoursDay {
  const OpeningHoursDay({
    required this.open,
    required this.close,
    required this.closed,
  });

  final String open;
  final String close;
  final bool closed;

  factory OpeningHoursDay.fromJson(Map<String, dynamic> json) =>
      OpeningHoursDay(
        open: json['open'] as String? ?? '',
        close: json['close'] as String? ?? '',
        closed: json['closed'] as bool? ?? false,
      );
}

class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    this.description = '',
    this.logoUrl = '',
    this.phone = '',
    this.formattedAddress = '',
    this.latitude = 0,
    this.longitude = 0,
    this.timezone = '',
    this.deliveryFee = 0,
    this.minOrderAmount = 0,
    this.estimatedPickupTime = 0,
    this.estimatedDeliveryTime = 0,
    this.currency = 'usd',
    this.openingHours = const {},
    this.manualClosed = false,
    this.cuisineTags = const [],
    this.averageRating = 0,
    this.ratingCount = 0,
    this.averagePrepMinutes = 0,
    this.distanceKm,
    this.featured = false,
  });

  final String id;
  final String name;
  final String description;
  final String logoUrl;
  final String phone;
  final String formattedAddress;
  final double latitude;
  final double longitude;
  final String timezone;
  final double deliveryFee;
  final double minOrderAmount;
  final int estimatedPickupTime;
  final int estimatedDeliveryTime;
  final String currency;
  final Map<String, OpeningHoursDay> openingHours;
  final bool manualClosed;
  final List<String> cuisineTags;
  final double averageRating;
  final int ratingCount;
  final int averagePrepMinutes;
  final double? distanceKm;
  final bool featured;

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    final tags = json['cuisine_tags'];
    final hours = json['opening_hours'];
    return Restaurant(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      logoUrl: json['logo_url'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      formattedAddress: json['formatted_address'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      timezone: json['timezone'] as String? ?? '',
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 0,
      minOrderAmount: (json['min_order_amount'] as num?)?.toDouble() ?? 0,
      estimatedPickupTime: (json['estimated_pickup_time'] as num?)?.toInt() ?? 0,
      estimatedDeliveryTime:
          (json['estimated_delivery_time'] as num?)?.toInt() ?? 0,
      currency: json['currency'] as String? ?? 'usd',
      openingHours: hours is Map<String, dynamic>
          ? hours.map((k, v) => MapEntry(
                k,
                OpeningHoursDay.fromJson(
                    v is Map<String, dynamic> ? v : const {}),
              ))
          : const {},
      manualClosed: json['manual_closed'] as bool? ?? false,
      cuisineTags: tags is List
          ? tags.whereType<String>().toList(growable: false)
          : const [],
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0,
      ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
      averagePrepMinutes:
          (json['average_prep_minutes'] as num?)?.toInt() ?? 0,
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
      featured: (json['featured'] as bool?) ?? (json['is_featured'] as bool?) ?? false,
    );
  }
}
