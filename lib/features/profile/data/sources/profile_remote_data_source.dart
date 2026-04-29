import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../auth/data/models/customer_profile.dart';

class PresignResponse {
  const PresignResponse({required this.uploadUrl, required this.publicUrl});
  final String uploadUrl;
  final String publicUrl;

  factory PresignResponse.fromJson(Map<String, dynamic> json) =>
      PresignResponse(
        uploadUrl: json['upload_url'] as String? ?? '',
        publicUrl: json['public_url'] as String? ?? '',
      );
}

class ProfileRemoteDataSource {
  ProfileRemoteDataSource(this._client);

  final ApiClient _client;

  Future<CustomerProfile> getProfile() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiEndpoints.meProfile,
    );
    return CustomerProfile.fromJson(res.data ?? const {});
  }

  Future<CustomerProfile> updateProfile({
    required String fullName,
    required String phone,
    String defaultAddress = '',
    String? photoUrl,
  }) async {
    final body = <String, dynamic>{
      'full_name': fullName,
      'phone': phone,
      'default_address': defaultAddress,
    };
    if (photoUrl != null) body['photo_url'] = photoUrl;
    final res = await _client.put<Map<String, dynamic>>(
      ApiEndpoints.meProfile,
      data: body,
    );
    return CustomerProfile.fromJson(res.data ?? const {});
  }

  Future<PresignResponse> presignAvatar({
    required String filename,
    required String contentType,
    required int size,
  }) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiEndpoints.myUploadsPresign,
      data: {
        'filename': filename,
        'content_type': contentType,
        'size': size,
      },
    );
    return PresignResponse.fromJson(res.data ?? const {});
  }

  /// Uploads bytes to a pre-signed S3 URL using a fresh Dio (no auth
  /// interceptors) so the JWT cookie isn't sent to S3.
  Future<void> putBytes(String uploadUrl, List<int> bytes, String contentType) async {
    final dio = Dio();
    await dio.put<void>(
      uploadUrl,
      data: bytes,
      options: Options(
        headers: {
          'Content-Type': contentType,
          'Content-Length': bytes.length,
        },
        sendTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );
  }

  Future<List<SavedAddress>> listAddresses() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiEndpoints.meAddresses,
    );
    final list = res.data?['addresses'];
    if (list is! List) return const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(SavedAddress.fromJson)
        .toList(growable: false);
  }

  Future<SavedAddress> addAddress({
    required String label,
    required String address,
    required String city,
    required String state,
    required String zip,
    double? lat,
    double? lng,
  }) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiEndpoints.meAddresses,
      data: {
        'label': label,
        'address': address,
        'city': city,
        'state': state,
        'zip': zip,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
      },
    );
    return SavedAddress.fromJson(res.data ?? const {});
  }

  Future<void> removeAddress(String id) async {
    await _client.delete<void>(ApiEndpoints.meAddressById(id));
  }
}
