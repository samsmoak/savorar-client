import '../models/menu_item.dart';
import '../models/restaurant.dart';
import '../sources/restaurant_remote_data_source.dart';

class RestaurantRepository {
  RestaurantRepository(this._remote);
  final RestaurantRemoteDataSource _remote;

  Future<Restaurant> get(String id) => _remote.getRestaurant(id);
  Future<bool> isOpen(String id) => _remote.isOpen(id);
  Future<List<MenuCategory>> menu(String id) => _remote.getMenu(id);
}
