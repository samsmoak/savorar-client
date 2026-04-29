import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../../auth/presentation/widgets/error_pill.dart';
import '../bloc/profile_bloc.dart';

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({super.key});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  late final TextEditingController _name;
  late final TextEditingController _phone;

  bool _triedSave = false;
  static const _maxBytes = 4 * 1024 * 1024; // 4 MB

  @override
  void initState() {
    super.initState();
    final p = context.read<ProfileBloc>().state.profile;
    _name = TextEditingController(text: p?.fullName ?? '');
    _phone = TextEditingController(text: p?.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _showPhotoOptions() {
    if (Platform.isIOS) {
      showCupertinoModalPopup<void>(
        context: context,
        builder: (_) => CupertinoActionSheet(
          actions: [
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(context);
                _pickPhotoFrom(ImageSource.camera);
              },
              child: const Text('Camera'),
            ),
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(context);
                _pickPhotoFrom(ImageSource.gallery);
              },
              child: const Text('Photo Library'),
            ),
          ],
          cancelButton: CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context),
            isDestructiveAction: false,
            child: const Text('Cancel'),
          ),
        ),
      );
    } else {
      showModalBottomSheet<void>(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (_) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickPhotoFrom(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Photo Library'),
                onTap: () {
                  Navigator.pop(context);
                  _pickPhotoFrom(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      );
    }
  }

  Future<void> _pickPhotoFrom(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 90,
    );
    if (picked == null || !mounted) return;

    final file = File(picked.path);
    final size = await file.length();
    if (size > _maxBytes) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Image too large (max 4 MB)'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!mounted) return;
    context.read<ProfileBloc>().add(ProfilePhotoUploadRequested(file));
  }

  void _save() {
    setState(() => _triedSave = true);
    if (_name.text.trim().isEmpty) return;
    context.read<ProfileBloc>().add(
          ProfileUpdateRequested(
            fullName: _name.text.trim(),
            phone: _phone.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: BlocConsumer<ProfileBloc, ProfileState>(
        listenWhen: (prev, curr) =>
            prev.status == ProfileStatus.saving &&
            curr.status == ProfileStatus.ready,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated')),
          );
          if (Navigator.canPop(context)) context.pop();
        },
        builder: (context, state) {
          final busy = state.status == ProfileStatus.saving;
          final uploading = state.status == ProfileStatus.uploading;
          final photoUrl = state.profile?.photoUrl;

          return SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.xl2),
              child: ListView(
                children: [
                  const SizedBox(height: AppSpacing.xl2),
                  Center(
                    child: GestureDetector(
                      onTap: uploading ? null : _showPhotoOptions,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 92,
                            height: 92,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.goldDeep,
                                width: 2.5,
                              ),
                            ),
                            child: ClipOval(
                              child: photoUrl != null && photoUrl.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: photoUrl,
                                      fit: BoxFit.cover,
                                      width: 88,
                                      height: 88,
                                    )
                                  : Container(
                                      width: 88,
                                      height: 88,
                                      color: AppColors.surfaceElevated,
                                      child: const Icon(
                                        Icons.person,
                                        size: 44,
                                        color: AppColors.textHint,
                                      ),
                                    ),
                            ),
                          ),
                          if (uploading)
                            const SizedBox(
                              width: 92,
                              height: 92,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.goldDeep,
                              ),
                            )
                          else
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.goldDeep,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt,
                                  size: 14,
                                  color: AppColors.blackPure,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl2),
                  ErrorPill(
                    message: state.status == ProfileStatus.error
                        ? state.errorMessage
                        : null,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AuthTextField(controller: _name, label: 'Full name'),
                      if (_triedSave && _name.text.trim().isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 4, left: 4),
                          child: Text(
                            'Name is required',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.error),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AuthTextField(
                    controller: _phone,
                    label: 'Phone',
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: AppSpacing.xl2),
                  PrimaryButton(
                    label: 'Save changes',
                    loading: busy,
                    onPressed: (busy || uploading) ? null : _save,
                  ),
                ],
              ),
            ),
          );
        },
      ),
      ),
    );
  }
}
