import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/order.dart';

class OrdersRemoteDataSource {
  OrdersRemoteDataSource(this._client);
  final ApiClient _client;

  Future<List<Order>> listMine({String? restaurantId}) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiEndpoints.myOrders,
      queryParameters: restaurantId != null
          ? {'restaurant_id': restaurantId}
          : null,
    );
    final list = res.data?['orders'] ?? res.data?['items'] ?? res.data?['data'];
    if (list is! List) return const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(Order.fromJson)
        .toList(growable: false);
  }

  Future<Order> trackByNumber({
    required String restaurantId,
    required String orderNumber,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiEndpoints.orderTracking(restaurantId, orderNumber),
    );
    return Order.fromJson(res.data ?? const {});
  }
}
