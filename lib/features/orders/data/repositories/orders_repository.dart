import '../models/order.dart';
import '../sources/orders_remote_data_source.dart';

class OrdersRepository {
  OrdersRepository(this._remote);
  final OrdersRemoteDataSource _remote;

  Future<List<Order>> mine({String? restaurantId}) =>
      _remote.listMine(restaurantId: restaurantId);

  Future<Order> track({
    required String restaurantId,
    required String orderNumber,
  }) =>
      _remote.trackByNumber(
        restaurantId: restaurantId,
        orderNumber: orderNumber,
      );
}
