import 'package:dio/dio.dart';

import '../config/app_config.dart';

/// Outcome of [PlacesService.autocomplete] — distinguishes "no API key
/// configured" and "request failed" from a normal empty result list so
/// the UI can show a useful message instead of a silent blank state.
sealed class AutocompleteResult {
  const AutocompleteResult();
}

class AutocompleteOk extends AutocompleteResult {
  const AutocompleteOk(this.suggestions);
  final List<PlaceSuggestion> suggestions;
}

class AutocompleteNoKey extends AutocompleteResult {
  const AutocompleteNoKey();
}

class AutocompleteError extends AutocompleteResult {
  const AutocompleteError(this.message);
  final String message;
}

class PlaceSuggestion {
  const PlaceSuggestion({
    required this.placeId,
    required this.mainText,
    required this.secondaryText,
  });
  final String placeId;
  final String mainText;
  final String secondaryText;
}

class PlaceDetails {
  const PlaceDetails({
    required this.address,
    required this.city,
    required this.state,
    required this.zip,
    this.lat,
    this.lng,
  });
  final String address;
  final String city;
  final String state;
  final String zip;
  final double? lat;
  final double? lng;
}

class PlacesService {
  PlacesService() {
    _dio = Dio(BaseOptions(baseUrl: 'https://places.googleapis.com'))
      ..interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers['X-Goog-Api-Key'] = AppConfig.googleMapsApiKey;
          handler.next(options);
        },
      ));
  }

  late final Dio _dio;

  Future<AutocompleteResult> autocomplete(String query) async {
    if (query.trim().isEmpty) return const AutocompleteOk(<PlaceSuggestion>[]);
    if (!AppConfig.hasMapsKey) return const AutocompleteNoKey();
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/v1/places:autocomplete',
        data: {'input': query},
        options: Options(headers: {
          'X-Goog-FieldMask':
              'suggestions.placePrediction.placeId,suggestions.placePrediction.structuredFormat',
        }),
      );
      final raw = res.data?['suggestions'];
      if (raw is! List) return const AutocompleteOk(<PlaceSuggestion>[]);
      final results = <PlaceSuggestion>[];
      for (final item in raw) {
        final pred = item['placePrediction'];
        if (pred == null) continue;
        final placeId = pred['placeId'] as String? ?? '';
        final fmt = pred['structuredFormat'];
        final main = fmt?['mainText']?['text'] as String? ?? '';
        final secondary = fmt?['secondaryText']?['text'] as String? ?? '';
        if (placeId.isNotEmpty) {
          results.add(PlaceSuggestion(
            placeId: placeId,
            mainText: main,
            secondaryText: secondary,
          ));
        }
      }
      return AutocompleteOk(results);
    } on DioException catch (e) {
      return AutocompleteError(e.message ?? 'Network error');
    } catch (e) {
      return AutocompleteError(e.toString());
    }
  }

  // Returns address fields AND lat/lng for the given place.
  Future<PlaceDetails?> getPlaceDetails(String placeId) async {
    if (!AppConfig.hasMapsKey) return null;
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/v1/places/$placeId',
        options: Options(headers: {
          'X-Goog-FieldMask': 'addressComponents,location',
        }),
      );
      final data = res.data;
      if (data == null) return null;
      final components = data['addressComponents'];
      if (components is! List) return null;
      final parsed = _parseComponents(components);
      if (parsed == null) return null;

      final loc = data['location'] as Map<String, dynamic>?;
      final lat = (loc?['latitude'] as num?)?.toDouble();
      final lng = (loc?['longitude'] as num?)?.toDouble();

      return PlaceDetails(
        address: parsed.address,
        city: parsed.city,
        state: parsed.state,
        zip: parsed.zip,
        lat: lat,
        lng: lng,
      );
    } catch (_) {
      return null;
    }
  }

  static PlaceDetails? _parseComponents(List<dynamic> components) {
    String streetNumber = '';
    String route = '';
    String city = '';
    String state = '';
    String zip = '';

    for (final c in components) {
      final types = (c['types'] as List?)?.cast<String>() ?? [];
      final longText = c['longText'] as String? ?? '';
      final shortText = c['shortText'] as String? ?? '';
      if (types.contains('street_number')) streetNumber = longText;
      if (types.contains('route')) route = longText;
      if (types.contains('locality')) city = longText;
      if (types.contains('administrative_area_level_1')) state = shortText;
      if (types.contains('postal_code')) zip = longText;
    }

    final address =
        [streetNumber, route].where((s) => s.isNotEmpty).join(' ').trim();
    if (address.isEmpty && city.isEmpty) return null;
    return PlaceDetails(address: address, city: city, state: state, zip: zip);
  }

  /// Parses Google Geocoding API address_components into [PlaceDetails].
  static PlaceDetails? parseGeocodingComponents(
    List<dynamic> components, {
    double? lat,
    double? lng,
  }) {
    String streetNumber = '';
    String route = '';
    String city = '';
    String state = '';
    String zip = '';

    for (final c in components) {
      final types = (c['types'] as List?)?.cast<String>() ?? [];
      final longName = c['long_name'] as String? ?? '';
      final shortName = c['short_name'] as String? ?? '';
      if (types.contains('street_number')) streetNumber = longName;
      if (types.contains('route')) route = longName;
      if (types.contains('locality')) city = longName;
      if (types.contains('administrative_area_level_1')) state = shortName;
      if (types.contains('postal_code')) zip = longName;
    }

    final address =
        [streetNumber, route].where((s) => s.isNotEmpty).join(' ').trim();
    if (address.isEmpty && city.isEmpty) return null;
    return PlaceDetails(
        address: address, city: city, state: state, zip: zip, lat: lat, lng: lng);
  }
}
