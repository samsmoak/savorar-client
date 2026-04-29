import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import '../config/app_config.dart';
import 'places_service.dart';

class LocationService {
  final _dio = Dio();

  Future<PlaceDetails?> reverseGeocode(double lat, double lng) async {
    if (!AppConfig.hasMapsKey) return null;
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        'https://maps.googleapis.com/maps/api/geocode/json',
        queryParameters: {
          'latlng': '$lat,$lng',
          'key': AppConfig.googleMapsApiKey,
        },
      );
      final results = res.data?['results'];
      if (results is! List || results.isEmpty) return null;
      final components = results.first['address_components'];
      if (components is! List) return null;
      return PlacesService.parseGeocodingComponents(components, lat: lat, lng: lng);
    } catch (_) {
      return null;
    }
  }

  Future<PlaceDetails?> getCurrentAddress() async {
    if (!AppConfig.hasMapsKey) return null;

    final status = await Permission.location.request();
    if (!status.isGranted) return null;

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );

      final res = await _dio.get<Map<String, dynamic>>(
        'https://maps.googleapis.com/maps/api/geocode/json',
        queryParameters: {
          'latlng': '${position.latitude},${position.longitude}',
          'key': AppConfig.googleMapsApiKey,
        },
      );

      final results = res.data?['results'];
      if (results is! List || results.isEmpty) return null;
      final components = results.first['address_components'];
      if (components is! List) return null;
      return PlacesService.parseGeocodingComponents(
        components,
        lat: position.latitude,
        lng: position.longitude,
      );
    } catch (_) {
      return null;
    }
  }
}
