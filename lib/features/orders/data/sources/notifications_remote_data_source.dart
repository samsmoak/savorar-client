import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/notification.dart';

class NotificationsRemoteDataSource {
  NotificationsRemoteDataSource(this._client);
  final ApiClient _client;

  Future<List<AppNotification>> list() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiEndpoints.myNotifications,
    );
    final raw = res.data?['notifications'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(AppNotification.fromJson)
        .toList(growable: false);
  }

  Future<void> markRead({List<String>? ids}) async {
    await _client.post<void>(
      ApiEndpoints.myNotificationsMarkRead,
      data: ids != null ? {'ids': ids} : <String, dynamic>{},
    );
  }
}
