class Review {
  const Review({
    required this.id,
    required this.restaurantId,
    required this.orderId,
    required this.customerId,
    required this.rating,
    this.comment = '',
    required this.createdAt,
  });

  final String id;
  final String restaurantId;
  final String orderId;
  final String customerId;
  final int rating;
  final String comment;
  final DateTime createdAt;

  factory Review.fromJson(Map<String, dynamic> json) {
    final created = json['created_at'] as String?;
    return Review(
      id: json['id'] as String? ?? '',
      restaurantId: json['restaurant_id'] as String? ?? '',
      orderId: json['order_id'] as String? ?? '',
      customerId: json['customer_id'] as String? ?? '',
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: json['comment'] as String? ?? '',
      createdAt: created != null
          ? (DateTime.tryParse(created) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}
