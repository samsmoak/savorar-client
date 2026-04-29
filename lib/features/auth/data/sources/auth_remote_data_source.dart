import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/auth_session.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._client);

  final ApiClient _client;

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiEndpoints.authLogin,
      data: {'email': email, 'password': password},
    );
    return AuthSession.fromJson(res.data ?? const {});
  }

  Future<AuthSession> signupCustomer({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiEndpoints.authSignupCustomer,
      data: {
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'password': password,
      },
    );
    return AuthSession.fromJson(res.data ?? const {});
  }

  Future<AuthSession> googleSignIn(String idToken) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiEndpoints.authGoogle,
      data: {'id_token': idToken},
    );
    return AuthSession.fromJson(res.data ?? const {});
  }

  Future<EmailAvailability> emailAvailable(String email) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiEndpoints.authEmailAvailable,
      data: {'email': email},
    );
    return EmailAvailability.fromJson(res.data ?? const {});
  }

  Future<void> signout() async {
    await _client.post<void>(ApiEndpoints.authSignout);
  }
}
