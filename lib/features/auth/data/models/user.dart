class User {
  const User({
    required this.id,
    required this.email,
    required this.fullName,
    this.phone,
    this.emailVerified = false,
  });

  final String id;
  final String email;
  final String fullName;
  final String? phone;
  final bool emailVerified;

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as String? ?? '',
        email: json['email'] as String? ?? '',
        fullName: json['full_name'] as String? ?? '',
        phone: json['phone'] as String?,
        emailVerified: json['email_verified'] as bool? ?? false,
      );
}
