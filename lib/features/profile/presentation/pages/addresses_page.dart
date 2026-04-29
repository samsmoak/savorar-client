import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/back_arrow.dart';
import '../../../../core/widgets/map_location_picker.dart';
import '../../../auth/data/models/customer_profile.dart';
import '../bloc/profile_bloc.dart';

/// Savorar "Select Delivery Address" — design 08.
class AddressesPage extends StatefulWidget {
  const AddressesPage({super.key});

  @override
  State<AddressesPage> createState() => _AddressesPageState();
}

class _AddressesPageState extends State<AddressesPage> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(const ProfileAddressesRequested());
  }

  Future<void> _openMapPicker() async {
    final result = await MapLocationPicker.show(context);
    if (result == null || !mounted) return;
    context.read<ProfileBloc>().add(
          ProfileAddressAddRequested(
            label: result.label,
            address: result.address,
            city: result.city,
            state: result.state,
            zip: result.zip,
            lat: result.lat,
            lng: result.lng,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: const [
                      BackArrow(),
                      Expanded(
                        child: Text(
                          'Select Delivery Address',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                      SizedBox(width: 32),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.add_location_alt_outlined,
                          color: Colors.white),
                      label: const Text(
                        'Add New Address',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16),
                      ),
                      onPressed: _openMapPicker,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Saved Addresses',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: state.addresses.isEmpty
                        ? const _EmptyAddresses()
                        : ListView.separated(
                            padding: const EdgeInsets.only(bottom: 24),
                            itemCount: state.addresses.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) => _AddressTile(
                              address: state.addresses[i],
                              onTap: () =>
                                  context.pop(state.addresses[i].id),
                              onDelete: () =>
                                  context.read<ProfileBloc>().add(
                                        ProfileAddressRemoveRequested(
                                            state.addresses[i].id),
                                      ),
                            ),
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EmptyAddresses extends StatelessWidget {
  const _EmptyAddresses();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.location_on_outlined, color: AppColors.text3, size: 64),
          SizedBox(height: 12),
          Text('No saved addresses',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text)),
          SizedBox(height: 6),
          Text('Tap "Add New Address" to pick your location on the map.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.text3)),
        ],
      ),
    );
  }
}

class _AddressTile extends StatelessWidget {
  const _AddressTile({
    required this.address,
    required this.onTap,
    required this.onDelete,
  });
  final SavedAddress address;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface3,
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.location_on,
                  size: 20, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    address.oneLine,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                      height: 1.3,
                    ),
                  ),
                  if (address.label.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        address.label,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.text2),
                      ),
                    ),
                ],
              ),
            ),
            IconButton(
              onPressed: onDelete,
              padding: EdgeInsets.zero,
              constraints:
                  const BoxConstraints(minWidth: 28, minHeight: 28),
              icon: const Icon(Icons.delete_outline,
                  size: 16, color: AppColors.text3),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: AppColors.text3, size: 18),
          ],
        ),
      ),
    );
  }
}
