class Membership {
  const Membership({
    required this.restaurantId,
    required this.restaurantName,
    required this.role,
  });

  final String restaurantId;
  final String restaurantName;
  final String role;

  factory Membership.fromJson(Map<String, dynamic> json) => Membership(
        restaurantId: json['restaurant_id'] as String? ?? '',
        restaurantName: json['restaurant_name'] as String? ?? '',
        role: json['role'] as String? ?? '',
      );
}
