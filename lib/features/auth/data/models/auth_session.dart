import 'customer_profile.dart';
import 'membership.dart';
import 'user.dart';

class AuthSession {
  const AuthSession({
    required this.token,
    required this.user,
    this.profile,
    this.isAdmin = false,
    this.memberships = const [],
    this.isNewUser = false,
  });

  final String token;
  final User user;
  final CustomerProfile? profile;
  final bool isAdmin;
  final List<Membership> memberships;

  /// True if the backend just created this account during the latest
  /// sign-in. The Welcome flow uses this to route new users into the
  /// taste-profile setup before they hit Home.
  final bool isNewUser;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final ms = json['memberships'];
    return AuthSession(
      token: json['token'] as String? ?? '',
      user: User.fromJson(json['user'] as Map<String, dynamic>? ?? const {}),
      profile: json['profile'] is Map<String, dynamic>
          ? CustomerProfile.fromJson(json['profile'] as Map<String, dynamic>)
          : null,
      isAdmin: json['is_admin'] as bool? ?? false,
      memberships: ms is List
          ? ms
              .whereType<Map<String, dynamic>>()
              .map(Membership.fromJson)
              .toList(growable: false)
          : const [],
      isNewUser: json['is_new_user'] as bool? ?? false,
    );
  }

  AuthSession copyWith({CustomerProfile? profile, bool? isNewUser}) {
    return AuthSession(
      token: token,
      user: user,
      profile: profile ?? this.profile,
      isAdmin: isAdmin,
      memberships: memberships,
      isNewUser: isNewUser ?? this.isNewUser,
    );
  }
}

class EmailAvailability {
  const EmailAvailability({required this.available, this.registeredAs});

  final bool available;
  final String? registeredAs;

  factory EmailAvailability.fromJson(Map<String, dynamic> json) =>
      EmailAvailability(
        available: json['available'] as bool? ?? false,
        registeredAs: json['registered_as'] as String?,
      );
}
