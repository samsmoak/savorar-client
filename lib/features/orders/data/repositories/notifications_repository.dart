import '../models/notification.dart';
import '../sources/notifications_remote_data_source.dart';

class NotificationsRepository {
  NotificationsRepository(this._remote);
  final NotificationsRemoteDataSource _remote;

  Future<List<AppNotification>> list() => _remote.list();

  Future<void> markRead({List<String>? ids}) => _remote.markRead(ids: ids);
}
