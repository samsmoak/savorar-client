import '../sources/discovery_remote_data_source.dart';

class DiscoveryRepository {
  DiscoveryRepository(this._remote);
  final DiscoveryRemoteDataSource _remote;

  Future<DiscoveryListResult> list({
    String? query,
    String? cuisine,
    double? lat,
    double? lng,
    int limit = 25,
    int offset = 0,
  }) =>
      _remote.list(
        query: query,
        cuisine: cuisine,
        lat: lat,
        lng: lng,
        limit: limit,
        offset: offset,
      );

  Future<DiscoveryListResult> search({
    required String query,
    String? cuisine,
    double? lat,
    double? lng,
    int limit = 25,
    int offset = 0,
  }) =>
      _remote.search(
        query: query,
        cuisine: cuisine,
        lat: lat,
        lng: lng,
        limit: limit,
        offset: offset,
      );

  Future<List<String>> suggest(String prefix) => _remote.suggest(prefix);
}
