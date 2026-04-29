import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/menu_item.dart';
import '../models/restaurant.dart';

class RestaurantRemoteDataSource {
  RestaurantRemoteDataSource(this._client);
  final ApiClient _client;

  Future<Restaurant> getRestaurant(String id) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiEndpoints.restaurantFull(id),
    );
    return Restaurant.fromJson(res.data ?? const {});
  }

  /// Backend's `/restaurant/status` returns
  /// `{manual_closed, opening_hours, timezone, currency, name, id}`.
  /// We treat the restaurant as open when it isn't manually closed and the
  /// current local-time falls inside today's opening window.
  Future<bool> isOpen(String id) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiEndpoints.restaurantStatus(id),
    );
    final body = res.data ?? const <String, dynamic>{};
    if (body['manual_closed'] as bool? ?? false) return false;
    final hours = body['opening_hours'];
    if (hours is! Map<String, dynamic>) return true;
    return _isWithinHours(hours, body['timezone'] as String? ?? '');
  }

  bool _isWithinHours(Map<String, dynamic> hours, String timezone) {
    // Use local device time as a proxy when the backend doesn't provide
    // a timezone. Good enough for a "show closed" hint — actual order
    // creation is gated on the server.
    final now = DateTime.now();
    const days = [
      'sunday', 'monday', 'tuesday', 'wednesday',
      'thursday', 'friday', 'saturday',
    ];
    final dayKey = days[now.weekday % 7];
    final today = hours[dayKey];
    if (today is! Map<String, dynamic>) return true;
    if (today['closed'] as bool? ?? false) return false;
    final open = today['open'] as String? ?? '';
    final close = today['close'] as String? ?? '';
    if (open.isEmpty || close.isEmpty) return true;
    final cur = now.hour * 60 + now.minute;
    final o = _parseHm(open);
    final c = _parseHm(close);
    if (o == null || c == null) return true;
    if (c <= o) {
      // Overnight (e.g. 22:00 → 02:00).
      return cur >= o || cur < c;
    }
    return cur >= o && cur < c;
  }

  int? _parseHm(String s) {
    final parts = s.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return h * 60 + m;
  }

  Future<List<MenuCategory>> getMenu(String restaurantId) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiEndpoints.restaurantMenu(restaurantId),
    );
    final list = res.data?['categories'];
    if (list is! List) return const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(MenuCategory.fromJson)
        .toList(growable: false);
  }
}
