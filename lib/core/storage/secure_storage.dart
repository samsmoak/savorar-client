import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Typed wrapper around `flutter_secure_storage`. Tokens MUST live here, never
/// in `SharedPreferences`.
class SecureStorageService {
  SecureStorageService([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock,
              ),
            );

  final FlutterSecureStorage _storage;

  static const _kAuthToken = 'savorar.auth.token';
  static const _kUserId = 'savorar.auth.user_id';

  Future<String?> readToken() => _storage.read(key: _kAuthToken);

  Future<void> writeToken(String token) =>
      _storage.write(key: _kAuthToken, value: token);

  Future<String?> readUserId() => _storage.read(key: _kUserId);

  Future<void> writeUserId(String userId) =>
      _storage.write(key: _kUserId, value: userId);

  Future<void> clear() async {
    await _storage.delete(key: _kAuthToken);
    await _storage.delete(key: _kUserId);
  }
}
