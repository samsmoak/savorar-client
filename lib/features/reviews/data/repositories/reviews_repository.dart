import '../models/review.dart';
import '../sources/reviews_remote_data_source.dart';

class ReviewsRepository {
  ReviewsRepository(this._remote);
  final ReviewsRemoteDataSource _remote;

  Future<List<Review>> listForRestaurant(
    String restaurantId, {
    int limit = 20,
    int offset = 0,
  }) =>
      _remote.listForRestaurant(restaurantId, limit: limit, offset: offset);

  Future<Review> create({
    required String orderId,
    required int rating,
    String comment = '',
  }) =>
      _remote.create(orderId: orderId, rating: rating, comment: comment);
}
