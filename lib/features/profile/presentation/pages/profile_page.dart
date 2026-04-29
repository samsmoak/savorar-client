import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_scaling.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../../../../core/widgets/savorar_avatar.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../bloc/profile_bloc.dart';

/// 04 · Profile page.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {

  @override
  Widget build(BuildContext context) {
    final scale = Scaling.of(context);
    final topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          if (state.status == ProfileStatus.loading && state.profile == null) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                  scale.s(16), topInset + scale.s(16), scale.s(16), 16),
              child: Column(
                children: const [
                  LoadingShimmer(height: 96),
                  SizedBox(height: 16),
                  LoadingShimmer(height: 240),
                ],
              ),
            );
          }
          if (state.status == ProfileStatus.error && state.profile == null) {
            return ErrorState(
              message: state.errorMessage,
              onRetry: () =>
                  context.read<ProfileBloc>().add(const ProfileLoadRequested()),
            );
          }
          final profile = state.profile;
          final fullName = (profile?.fullName ?? '').trim();
          final email = profile?.email ?? '';

          return ListView(
            padding: EdgeInsets.only(
              top: topInset + scale.s(12),
              bottom: scale.s(120),
            ),
            children: [
              _Header(
                scale: scale,
                fullName: fullName.isEmpty ? 'Guest' : fullName,
                email: email,
              ),
              SizedBox(height: scale.s(20)),
              _StatsRow(
                scale: scale,
                orders: state.orderCount,
                saved: state.savedCount,
                reviews: state.reviewCount,
              ),
              SizedBox(height: scale.s(14)),
              _QuickActions(scale: scale),
              SizedBox(height: scale.s(22)),
              _SectionLabel(scale: scale, text: 'ACCOUNT'),
              _MenuList(
                scale: scale,
                items: [
                  _MenuItem(
                      icon: Icons.badge_outlined,
                      label: 'Personal info',
                      onTap: () => context.push(AppRoutes.profileEdit)),
                  _MenuItem(
                      icon: Icons.location_on_outlined,
                      label: 'Saved addresses',
                      onTap: () => context.push(AppRoutes.addresses)),
                  _MenuItem(
                      icon: Icons.credit_card_outlined,
                      label: 'Payment methods',
                      onTap: () => context.push(AppRoutes.paymentMethods)),
                  _MenuItem(
                      icon: Icons.auto_awesome_outlined,
                      label: 'Taste profile',
                      iconColor: AppColors.primary,
                      onTap: () => context.push(AppRoutes.savorAiTaste)),
                  _MenuItem(
                      icon: Icons.favorite_border,
                      label: 'Favorites',
                      onTap: () => context.push(AppRoutes.favorites)),
                  _MenuItem(
                      icon: Icons.receipt_long_outlined,
                      label: 'Order history',
                      onTap: () => context.go(AppRoutes.orders)),
                  _MenuItem(
                      icon: Icons.notifications_outlined,
                      label: 'Notifications',
                      onTap: () => context.push(AppRoutes.notifications)),
                ],
              ),
              SizedBox(height: scale.s(20)),
              _SectionLabel(scale: scale, text: 'SUPPORT'),
              _MenuList(
                scale: scale,
                items: [
                  _MenuItem(
                      icon: Icons.help_outline,
                      label: 'Help center',
                      onTap: () {}),
                  _MenuItem(
                      icon: Icons.description_outlined,
                      label: 'Terms & privacy',
                      onTap: () {}),
                ],
              ),
              SizedBox(height: scale.s(20)),
              _SignOutTile(
                scale: scale,
                onTap: () => _confirmSignOut(context),
              ),
              SizedBox(height: scale.s(18)),
              Center(
                child: Text(
                  'Savorar · v1.4.2',
                  style: TextStyle(
                    fontSize: scale.fs(10),
                    color: AppColors.text4,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

void _confirmSignOut(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (sheet) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Sign out of Savorar?',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text)),
            const SizedBox(height: 12),
            const Text(
              'Your cart and saved cravings stay on this device.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.text3),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(sheet).pop(),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.hairline),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Cancel',
                          style: TextStyle(
                              color: AppColors.text,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(sheet).pop();
                        context
                            .read<AuthBloc>()
                            .add(const AuthSignOutRequested());
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Sign out',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({
    required this.scale,
    required this.fullName,
    required this.email,
  });
  final Scaling scale;
  final String fullName;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
      child: Container(
        padding: EdgeInsets.all(scale.s(16)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(scale.s(20)),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1F1F1F), Color(0xFF262626)],
          ),
          border: Border.all(color: AppColors.hairline),
        ),
        child: Row(
          children: [
            SavorarAvatar(size: scale.s(64)),
            SizedBox(width: scale.s(14)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: scale.fs(20),
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                      letterSpacing: -0.3,
                    ),
                  ),
                  if (email.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: scale.s(2)),
                      child: Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: scale.fs(12),
                          color: AppColors.text3,
                        ),
                      ),
                    ),
                  SizedBox(height: scale.s(10)),
                  GestureDetector(
                    onTap: () => context.push(AppRoutes.profileEdit),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: scale.s(12),
                        vertical: scale.s(6),
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit_outlined,
                              size: scale.s(12), color: AppColors.primary),
                          SizedBox(width: scale.s(6)),
                          Text(
                            'Edit profile',
                            style: TextStyle(
                              fontSize: scale.fs(11),
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.scale,
    required this.orders,
    required this.saved,
    required this.reviews,
  });
  final Scaling scale;
  final int orders;
  final int saved;
  final int reviews;

  @override
  Widget build(BuildContext context) {
    Widget cell(String value, String label, {bool accent = false}) => Expanded(
          child: Container(
            padding: EdgeInsets.all(scale.s(14)),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(scale.s(14)),
              border: Border.all(color: AppColors.hairline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (accent)
                      Container(
                        width: scale.s(6),
                        height: scale.s(6),
                        margin: EdgeInsets.only(right: scale.s(6)),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: scale.fs(22),
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: scale.s(2)),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: scale.fs(11),
                    fontWeight: FontWeight.w500,
                    color: AppColors.text3,
                  ),
                ),
              ],
            ),
          ),
        );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
      child: Row(
        children: [
          cell('$orders', 'Orders', accent: true),
          SizedBox(width: scale.s(8)),
          cell('$saved', 'Saved'),
          SizedBox(width: scale.s(8)),
          cell('$reviews', 'Reviews'),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.scale});
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    final tiles = <(IconData, String, String, VoidCallback)>[
      (
        Icons.replay,
        'Order again',
        'Past orders',
        () => context.go(AppRoutes.orders),
      ),
      (
        Icons.location_on_outlined,
        'Saved places',
        'Addresses',
        () => context.push(AppRoutes.addresses),
      ),
    ];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
      child: Row(
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            Expanded(child: _QuickTile(scale: scale, t: tiles[i])),
            if (i != tiles.length - 1) SizedBox(width: scale.s(10)),
          ],
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({required this.scale, required this.t});
  final Scaling scale;
  final (IconData, String, String, VoidCallback) t;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(scale.s(14)),
      child: InkWell(
        onTap: t.$4,
        borderRadius: BorderRadius.circular(scale.s(14)),
        child: Container(
          padding: EdgeInsets.symmetric(
              horizontal: scale.s(14), vertical: scale.s(14)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(scale.s(14)),
            border: Border.all(color: AppColors.hairline),
          ),
          child: Row(
            children: [
              Container(
                width: scale.s(36),
                height: scale.s(36),
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(scale.s(10)),
                ),
                alignment: Alignment.center,
                child: Icon(t.$1, size: scale.s(18), color: AppColors.text),
              ),
              SizedBox(width: scale.s(12)),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.$2,
                      style: TextStyle(
                        fontSize: scale.fs(13),
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    SizedBox(height: scale.s(2)),
                    Text(
                      t.$3,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: scale.fs(11),
                        color: AppColors.text3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.scale, required this.text});
  final Scaling scale;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        scale.s(20),
        scale.s(4),
        scale.s(16),
        scale.s(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: scale.fs(11),
          fontWeight: FontWeight.w800,
          color: AppColors.text4,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _MenuItem {
  _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;
}

class _MenuList extends StatelessWidget {
  const _MenuList({required this.scale, required this.items});
  final Scaling scale;
  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(scale.s(14)),
          border: Border.all(color: AppColors.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              _MenuRow(scale: scale, item: items[i]),
              if (i != items.length - 1)
                const Divider(height: 1, color: AppColors.hairline),
            ],
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.scale, required this.item});
  final Scaling scale;
  final _MenuItem item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      child: SizedBox(
        height: scale.s(56),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: scale.s(12)),
          child: Row(
            children: [
              Container(
                width: scale.s(36),
                height: scale.s(36),
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(scale.s(10)),
                ),
                alignment: Alignment.center,
                child: Icon(item.icon,
                    size: scale.s(18),
                    color: item.iconColor ?? AppColors.text2),
              ),
              SizedBox(width: scale.s(12)),
              Expanded(
                child: Text(
                  item.label,
                  style: TextStyle(
                    fontSize: scale.fs(14),
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ),
              Icon(Icons.chevron_right,
                  size: scale.s(18), color: AppColors.text3),
              SizedBox(width: scale.s(4)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignOutTile extends StatelessWidget {
  const _SignOutTile({required this.scale, required this.onTap});
  final Scaling scale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(scale.s(14)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(scale.s(14)),
          child: Container(
            height: scale.s(56),
            padding: EdgeInsets.symmetric(horizontal: scale.s(12)),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(scale.s(14)),
              border: Border.all(color: AppColors.hairline),
            ),
            child: Row(
              children: [
                Container(
                  width: scale.s(36),
                  height: scale.s(36),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(scale.s(10)),
                  ),
                  alignment: Alignment.center,
                  child: Icon(Icons.logout,
                      size: scale.s(18), color: AppColors.primary2),
                ),
                SizedBox(width: scale.s(12)),
                Expanded(
                  child: Text(
                    'Sign out',
                    style: TextStyle(
                      fontSize: scale.fs(14),
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
