import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/review.dart';

class ReviewsRemoteDataSource {
  ReviewsRemoteDataSource(this._client);
  final ApiClient _client;

  Future<List<Review>> listForRestaurant(
    String restaurantId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiEndpoints.restaurantReviews(restaurantId),
      queryParameters: {'limit': limit, 'offset': offset},
    );
    final list = res.data?['reviews'];
    if (list is! List) return const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(Review.fromJson)
        .toList(growable: false);
  }

  Future<Review> create({
    required String orderId,
    required int rating,
    String comment = '',
  }) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiEndpoints.myReviews,
      data: {
        'order_id': orderId,
        'rating': rating,
        if (comment.isNotEmpty) 'comment': comment,
      },
    );
    return Review.fromJson(res.data ?? const {});
  }
}
