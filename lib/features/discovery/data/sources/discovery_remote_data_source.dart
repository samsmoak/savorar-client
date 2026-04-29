import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../restaurant/data/models/restaurant.dart';

class DiscoveryRemoteDataSource {
  DiscoveryRemoteDataSource(this._client);
  final ApiClient _client;

  Future<DiscoveryListResult> list({
    String? query,
    String? cuisine,
    double? lat,
    double? lng,
    int limit = 25,
    int offset = 0,
  }) =>
      _fetchList(ApiEndpoints.restaurantList,
          query: query,
          cuisine: cuisine,
          lat: lat,
          lng: lng,
          limit: limit,
          offset: offset);

  Future<DiscoveryListResult> search({
    required String query,
    String? cuisine,
    double? lat,
    double? lng,
    int limit = 25,
    int offset = 0,
  }) =>
      _fetchList(ApiEndpoints.restaurantSearch,
          query: query,
          cuisine: cuisine,
          lat: lat,
          lng: lng,
          limit: limit,
          offset: offset);

  Future<List<String>> suggest(String prefix) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiEndpoints.restaurantSearchSuggest,
      queryParameters: {'q': prefix},
    );
    final list = res.data?['suggestions'];
    if (list is! List) return const [];
    return list.whereType<String>().toList(growable: false);
  }

  Future<DiscoveryListResult> _fetchList(
    String path, {
    String? query,
    String? cuisine,
    double? lat,
    double? lng,
    required int limit,
    required int offset,
  }) async {
    final params = <String, dynamic>{
      if (query != null && query.isNotEmpty) 'q': query,
      if (cuisine != null && cuisine.isNotEmpty) 'cuisine': cuisine,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      'limit': limit,
      'offset': offset,
    };
    final res = await _client.get<Map<String, dynamic>>(
      path,
      queryParameters: params,
    );
    final raw = res.data?['restaurants'];
    final restaurants = raw is List
        ? raw
            .whereType<Map<String, dynamic>>()
            .map(Restaurant.fromJson)
            .toList(growable: false)
        : <Restaurant>[];
    return DiscoveryListResult(
      restaurants: restaurants,
      total: (res.data?['total'] as num?)?.toInt() ?? restaurants.length,
      limit: (res.data?['limit'] as num?)?.toInt() ?? limit,
      offset: (res.data?['offset'] as num?)?.toInt() ?? offset,
    );
  }
}

class DiscoveryListResult {
  const DiscoveryListResult({
    required this.restaurants,
    required this.total,
    required this.limit,
    required this.offset,
  });

  final List<Restaurant> restaurants;
  final int total;
  final int limit;
  final int offset;
}
