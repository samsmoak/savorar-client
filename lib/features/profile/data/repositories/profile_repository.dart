import '../../../auth/data/models/customer_profile.dart';
import '../sources/profile_remote_data_source.dart';

class ProfileRepository {
  ProfileRepository(this._remote);
  final ProfileRemoteDataSource _remote;

  Future<CustomerProfile> fetch() => _remote.getProfile();

  Future<CustomerProfile> update({
    required String fullName,
    required String phone,
    String defaultAddress = '',
    String? photoUrl,
  }) =>
      _remote.updateProfile(
        fullName: fullName,
        phone: phone,
        defaultAddress: defaultAddress,
        photoUrl: photoUrl,
      );

  Future<PresignResponse> presignAvatar({
    required String filename,
    required String contentType,
    required int size,
  }) =>
      _remote.presignAvatar(
        filename: filename,
        contentType: contentType,
        size: size,
      );

  Future<void> putBytes(String uploadUrl, List<int> bytes, String contentType) =>
      _remote.putBytes(uploadUrl, bytes, contentType);

  Future<List<SavedAddress>> listAddresses() => _remote.listAddresses();

  Future<SavedAddress> addAddress({
    required String label,
    required String address,
    required String city,
    required String state,
    required String zip,
    double? lat,
    double? lng,
  }) =>
      _remote.addAddress(
        label: label,
        address: address,
        city: city,
        state: state,
        zip: zip,
        lat: lat,
        lng: lng,
      );

  Future<void> removeAddress(String id) => _remote.removeAddress(id);
}
