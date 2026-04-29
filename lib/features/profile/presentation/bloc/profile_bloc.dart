import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../auth/data/models/customer_profile.dart';
import '../../data/repositories/profile_repository.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => const [];
}

class ProfileLoadRequested extends ProfileEvent {
  const ProfileLoadRequested();
}

class ProfileUpdateRequested extends ProfileEvent {
  const ProfileUpdateRequested({
    required this.fullName,
    required this.phone,
    this.defaultAddress = '',
  });
  final String fullName;
  final String phone;
  final String defaultAddress;

  @override
  List<Object?> get props => [fullName, phone, defaultAddress];
}

class ProfileAddressesRequested extends ProfileEvent {
  const ProfileAddressesRequested();
}

class ProfileAddressAddRequested extends ProfileEvent {
  const ProfileAddressAddRequested({
    required this.label,
    required this.address,
    required this.city,
    required this.state,
    required this.zip,
    this.lat,
    this.lng,
  });
  final String label;
  final String address;
  final String city;
  final String state;
  final String zip;
  final double? lat;
  final double? lng;

  @override
  List<Object?> get props => [label, address, city, state, zip, lat, lng];
}

class ProfileAddressRemoveRequested extends ProfileEvent {
  const ProfileAddressRemoveRequested(this.id);
  final String id;

  @override
  List<Object?> get props => [id];
}

class ProfilePhotoUploadRequested extends ProfileEvent {
  const ProfilePhotoUploadRequested(this.file);
  final File file;

  @override
  List<Object?> get props => [file.path];
}

enum ProfileStatus { idle, loading, ready, saving, uploading, error }

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.idle,
    this.profile,
    this.addresses = const [],
    this.errorMessage,
    this.orderCount = 0,
    this.savedCount = 0,
    this.reviewCount = 0,
  });

  final ProfileStatus status;
  final CustomerProfile? profile;
  final List<SavedAddress> addresses;
  final String? errorMessage;

  /// Lifetime totals shown on the Profile screen (Implementation §2.4).
  /// Populated from `GET /v1/me/stats`; default 0 until the call lands.
  final int orderCount;
  final int savedCount;
  final int reviewCount;

  ProfileState copyWith({
    ProfileStatus? status,
    CustomerProfile? profile,
    List<SavedAddress>? addresses,
    String? errorMessage,
    int? orderCount,
    int? savedCount,
    int? reviewCount,
    bool clearError = false,
  }) =>
      ProfileState(
        status: status ?? this.status,
        profile: profile ?? this.profile,
        addresses: addresses ?? this.addresses,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        orderCount: orderCount ?? this.orderCount,
        savedCount: savedCount ?? this.savedCount,
        reviewCount: reviewCount ?? this.reviewCount,
      );

  @override
  List<Object?> get props => [
        status,
        profile?.id,
        addresses,
        errorMessage,
        orderCount,
        savedCount,
        reviewCount,
      ];
}

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(this._repository) : super(const ProfileState()) {
    on<ProfileLoadRequested>(_load);
    on<ProfileUpdateRequested>(_update);
    on<ProfileAddressesRequested>(_loadAddresses);
    on<ProfileAddressAddRequested>(_addAddress);
    on<ProfileAddressRemoveRequested>(_removeAddress);
    on<ProfilePhotoUploadRequested>(_uploadPhoto);
  }

  final ProfileRepository _repository;

  Future<void> _load(
    ProfileLoadRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.loading, clearError: true));
    try {
      final profile = await _repository.fetch();
      emit(state.copyWith(status: ProfileStatus.ready, profile: profile));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: e.message,
      ));
    }
  }

  Future<void> _update(
    ProfileUpdateRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.saving, clearError: true));
    try {
      final profile = await _repository.update(
        fullName: event.fullName,
        phone: event.phone,
        defaultAddress: event.defaultAddress,
      );
      emit(state.copyWith(status: ProfileStatus.ready, profile: profile));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: e.message,
      ));
    }
  }

  Future<void> _loadAddresses(
    ProfileAddressesRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.loading, clearError: true));
    try {
      final addrs = await _repository.listAddresses();
      emit(state.copyWith(status: ProfileStatus.ready, addresses: addrs));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: e.message,
      ));
    }
  }

  Future<void> _addAddress(
    ProfileAddressAddRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.saving, clearError: true));
    try {
      final added = await _repository.addAddress(
        label: event.label,
        address: event.address,
        city: event.city,
        state: event.state,
        zip: event.zip,
        lat: event.lat,
        lng: event.lng,
      );
      emit(state.copyWith(
        status: ProfileStatus.ready,
        addresses: [...state.addresses, added],
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: e.message,
      ));
    }
  }

  Future<void> _removeAddress(
    ProfileAddressRemoveRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.saving, clearError: true));
    try {
      await _repository.removeAddress(event.id);
      emit(state.copyWith(
        status: ProfileStatus.ready,
        addresses:
            state.addresses.where((a) => a.id != event.id).toList(growable: false),
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: e.message,
      ));
    }
  }

  Future<void> _uploadPhoto(
    ProfilePhotoUploadRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.uploading, clearError: true));
    try {
      final bytes = await event.file.readAsBytes();
      final contentType = _contentTypeFor(event.file.path);
      final filename = event.file.uri.pathSegments.isNotEmpty
          ? event.file.uri.pathSegments.last
          : 'avatar.jpg';
      final presign = await _repository.presignAvatar(
        filename: filename,
        contentType: contentType,
        size: bytes.length,
      );
      await _repository.putBytes(presign.uploadUrl, bytes, contentType);
      final profile = await _repository.update(
        fullName: state.profile?.fullName ?? '',
        phone: state.profile?.phone ?? '',
        defaultAddress: state.profile?.defaultAddress ?? '',
        photoUrl: presign.publicUrl,
      );
      emit(state.copyWith(status: ProfileStatus.ready, profile: profile));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: e.message,
      ));
    }
  }

  String _contentTypeFor(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.gif')) return 'image/gif';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic') || lower.endsWith('.heif')) {
      return 'image/heic';
    }
    return 'image/jpeg';
  }
}
