class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.address,
    required this.city,
    required this.state,
    required this.zip,
    this.lat,
    this.lng,
  });

  final String id;
  final String label;
  final String address;
  final String city;
  final String state;
  final String zip;
  final double? lat;
  final double? lng;

  factory SavedAddress.fromJson(Map<String, dynamic> json) => SavedAddress(
        id: json['id'] as String? ?? '',
        label: json['label'] as String? ?? '',
        address: json['address'] as String? ?? '',
        city: json['city'] as String? ?? '',
        state: json['state'] as String? ?? '',
        zip: json['zip'] as String? ?? '',
        lat: (json['lat'] as num?)?.toDouble(),
        lng: (json['lng'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'label': label,
        'address': address,
        'city': city,
        'state': state,
        'zip': zip,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
      };

  String get oneLine => '$address, $city, $state $zip';
}

class CustomerProfile {
  const CustomerProfile({
    required this.id,
    required this.userId,
    required this.email,
    required this.fullName,
    required this.phone,
    this.defaultAddress = '',
    this.addresses = const [],
    this.photoUrl,
  });

  final String id;
  final String userId;
  final String email;
  final String fullName;
  final String phone;
  final String defaultAddress;
  final List<SavedAddress> addresses;
  final String? photoUrl;

  factory CustomerProfile.fromJson(Map<String, dynamic> json) {
    final list = json['addresses'];
    return CustomerProfile(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      defaultAddress: json['default_address'] as String? ?? '',
      addresses: list is List
          ? list
              .whereType<Map<String, dynamic>>()
              .map(SavedAddress.fromJson)
              .toList(growable: false)
          : const [],
      photoUrl: json['photo_url'] as String?,
    );
  }

  CustomerProfile copyWith({
    String? fullName,
    String? phone,
    String? defaultAddress,
    List<SavedAddress>? addresses,
    String? photoUrl,
  }) {
    return CustomerProfile(
      id: id,
      userId: userId,
      email: email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      defaultAddress: defaultAddress ?? this.defaultAddress,
      addresses: addresses ?? this.addresses,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
