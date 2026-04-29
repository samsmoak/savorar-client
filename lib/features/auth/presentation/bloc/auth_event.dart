import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => const [];
}

/// Fired once on app start. Reads any stored token; if present, the user is
/// considered signed-in until the next 401 reveals otherwise.
class AuthRestoreRequested extends AuthEvent {
  const AuthRestoreRequested();
}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({required this.email, required this.password});
  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

class AuthSignupRequested extends AuthEvent {
  const AuthSignupRequested({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
  });
  final String fullName;
  final String email;
  final String phone;
  final String password;

  @override
  List<Object?> get props => [fullName, email, phone, password];
}

class AuthGoogleSignInRequested extends AuthEvent {
  const AuthGoogleSignInRequested(this.idToken);
  final String idToken;

  @override
  List<Object?> get props => [idToken];
}

class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

/// Emitted internally when the 401 interceptor signals a forced logout.
class AuthForcedSignOut extends AuthEvent {
  const AuthForcedSignOut();
}
