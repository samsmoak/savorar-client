import 'dart:async';
import 'package:dio/dio.dart';
import '../storage/secure_storage.dart';

/// On any 401, clear the stored token and emit a logout signal so the
/// `AuthBloc` can transition the app to the unauthenticated state. Refresh
/// is intentionally not implemented (see spec A.2: 7-day TTL, no refresh).
class UnauthorizedInterceptor extends Interceptor {
  UnauthorizedInterceptor(this._storage, this._logoutSink);

  final SecureStorageService _storage;
  final StreamSink<void> _logoutSink;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      await _storage.clear();
      _logoutSink.add(null);
    }
    handler.next(err);
  }
}
