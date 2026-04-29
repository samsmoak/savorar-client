import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/config/app_config.dart';

/// Wraps `google_sign_in` 7.x. The backend validates the id_token's audience
/// against `GOOGLE_OAUTH_CLIENT_ID` (server-side env var), so we pass the
/// same value as `serverClientId` here so the issued token has that audience.
class GoogleAuthService {
  GoogleAuthService();

  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    if (!AppConfig.hasGoogleOAuth) {
      throw const GoogleAuthUnavailable(
        'Google sign-in is not configured for this build.',
      );
    }
    debugPrint(
      '[GoogleAuth] initialize serverClientId=${AppConfig.googleOAuthClientId}',
    );
    await GoogleSignIn.instance.initialize(
      serverClientId: AppConfig.googleOAuthClientId,
    );
    _initialized = true;
  }

  /// Returns the Google id_token for the signed-in account, or `null` if the
  /// user genuinely cancels.
  ///
  /// On Android, `google_sign_in` 7.x uses Credential Manager which can fail
  /// silent reauth with `[16] Account reauth failed.` when the cached
  /// credential state is stale. We mitigate by clearing state via `signOut()`
  /// before each attempt, and retrying once on the reauth failure.
  Future<String?> signInAndGetIdToken() async {
    await _ensureInitialized();
    return _attemptAuthenticate(retryAfterReauthFailure: true);
  }

  Future<String?> _attemptAuthenticate({
    required bool retryAfterReauthFailure,
  }) async {
    // Clear any stale Credential Manager state before requesting a token.
    try {
      await GoogleSignIn.instance.signOut();
    } catch (e) {
      debugPrint('[GoogleAuth] pre-signOut ignored: $e');
    }

    debugPrint('[GoogleAuth] calling authenticate()');
    try {
      final account = await GoogleSignIn.instance.authenticate();
      final auth = account.authentication;
      final idToken = auth.idToken;
      debugPrint(
        '[GoogleAuth] authenticate OK email=${account.email} '
        'idToken=${idToken == null ? "NULL" : "len=${idToken.length}"}',
      );
      return idToken;
    } on GoogleSignInException catch (e, st) {
      debugPrint(
        '[GoogleAuth] GoogleSignInException code=${e.code} '
        'description=${e.description} details=${e.details}',
      );
      debugPrint('[GoogleAuth] stack: $st');

      final desc = e.description ?? '';
      final isReauth = desc.contains('Account reauth failed') ||
          desc.contains('[16]');

      if (e.code == GoogleSignInExceptionCode.canceled && isReauth) {
        if (retryAfterReauthFailure) {
          debugPrint('[GoogleAuth] reauth failed — clearing state and retrying once');
          try {
            await GoogleSignIn.instance.disconnect();
          } catch (err) {
            debugPrint('[GoogleAuth] disconnect ignored: $err');
          }
          return _attemptAuthenticate(retryAfterReauthFailure: false);
        }
        // Surface a clearer error to the UI instead of silently returning null.
        throw const GoogleAuthUnavailable(
          'Google could not sign you in (account reauth failed). '
          'Try removing this Google account from device Settings → Passwords '
          '& accounts, then add it again, or clear the app data.',
        );
      }

      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null; // genuine user cancellation
      }
      rethrow;
    } catch (e, st) {
      debugPrint('[GoogleAuth] Unexpected ${e.runtimeType}: $e');
      debugPrint('[GoogleAuth] stack: $st');
      rethrow;
    }
  }

  Future<void> signOut() async {
    if (!_initialized) return;
    await GoogleSignIn.instance.signOut();
  }
}

class GoogleAuthUnavailable implements Exception {
  const GoogleAuthUnavailable(this.message);
  final String message;
  @override
  String toString() => 'GoogleAuthUnavailable: $message';
}
