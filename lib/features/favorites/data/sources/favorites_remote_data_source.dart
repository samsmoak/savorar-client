import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../restaurant/data/models/restaurant.dart';

class FavoritesRemoteDataSource {
  FavoritesRemoteDataSource(this._client);
  final ApiClient _client;

  Future<List<Restaurant>> list() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiEndpoints.myFavorites,
    );
    final list = res.data?['favorites'];
    if (list is! List) return const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(Restaurant.fromJson)
        .toList(growable: false);
  }

  Future<void> add(String restaurantId) async {
    await _client.post<Map<String, dynamic>>(
      ApiEndpoints.myFavorites,
      data: {'restaurant_id': restaurantId},
    );
  }

  Future<void> remove(String restaurantId) async {
    await _client.delete<void>(ApiEndpoints.myFavoriteById(restaurantId));
  }
}
