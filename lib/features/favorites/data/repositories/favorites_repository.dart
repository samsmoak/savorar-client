import '../../../restaurant/data/models/restaurant.dart';
import '../sources/favorites_remote_data_source.dart';

class FavoritesRepository {
  FavoritesRepository(this._remote);
  final FavoritesRemoteDataSource _remote;

  Future<List<Restaurant>> list() => _remote.list();
  Future<void> add(String id) => _remote.add(id);
  Future<void> remove(String id) => _remote.remove(id);
}
