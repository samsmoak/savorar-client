import '../../../../core/storage/secure_storage.dart';
import '../models/auth_session.dart';
import '../sources/auth_remote_data_source.dart';

class AuthRepository {
  AuthRepository({
    required AuthRemoteDataSource remote,
    required SecureStorageService storage,
  })  : _remote = remote,
        _storage = storage;

  final AuthRemoteDataSource _remote;
  final SecureStorageService _storage;

  Future<AuthSession> login(String email, String password) async {
    final session = await _remote.login(email: email, password: password);
    await _persist(session);
    return session;
  }

  Future<AuthSession> signup({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final session = await _remote.signupCustomer(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
    );
    await _persist(session);
    return session;
  }

  Future<AuthSession> googleSignIn(String idToken) async {
    final session = await _remote.googleSignIn(idToken);
    await _persist(session);
    return session;
  }

  Future<EmailAvailability> checkEmailAvailable(String email) =>
      _remote.emailAvailable(email);

  Future<void> signOut() async {
    try {
      await _remote.signout();
    } catch (_) {
      // /signout returns 204 unconditionally; tolerate transport errors so the
      // local session is always cleared.
    } finally {
      await _storage.clear();
    }
  }

  Future<bool> hasStoredToken() async {
    final token = await _storage.readToken();
    return token != null && token.isNotEmpty;
  }

  Future<String?> readStoredUserId() => _storage.readUserId();

  Future<void> _persist(AuthSession session) async {
    await _storage.writeToken(session.token);
    await _storage.writeUserId(session.user.id);
  }
}
