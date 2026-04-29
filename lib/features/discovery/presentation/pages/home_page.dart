import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_scaling.dart';
import '../../../../core/widgets/ai_badge.dart';
import '../../../../core/widgets/au_chip.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../../../favorites/presentation/bloc/favorites_bloc.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../bloc/discovery_bloc.dart';
import '../widgets/restaurant_card.dart';

/// 02 · Home — Discover.
///
/// Anatomy (top → bottom): top bar (address chip + bell) →
/// greeting + flavor question → flavor chip row →
/// "Ask Savor-AI" card → "Featured near you" section → restaurant
/// cards. The bottom tab bar is provided by the shell; the persistent
/// Cart Mini-bar is overlaid by the shell.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _activeFlavor;

  @override
  void initState() {
    super.initState();
    context.read<DiscoveryBloc>().add(const DiscoveryHomeRequested());
  }

  void _selectFlavor(String? tag) {
    setState(() => _activeFlavor = tag);
    context.read<DiscoveryBloc>().add(DiscoveryHomeRequested(cuisine: tag));
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Morning';
    if (h < 17) return 'Afternoon';
    return 'Evening';
  }

  @override
  Widget build(BuildContext context) {
    final scale = Scaling.of(context);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocBuilder<DiscoveryBloc, DiscoveryState>(
        builder: (context, state) {
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              context
                  .read<DiscoveryBloc>()
                  .add(DiscoveryHomeRequested(cuisine: _activeFlavor));
              await context
                  .read<DiscoveryBloc>()
                  .stream
                  .firstWhere((s) => s.status != DiscoveryStatus.loading);
            },
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _TopBar(scale: scale)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      scale.s(16),
                      scale.s(20),
                      scale.s(16),
                      0,
                    ),
                    child: Text(
                      '${_greeting()}, ${_firstName(context)} 👋',
                      style: TextStyle(
                        fontSize: scale.fs(22),
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      scale.s(16),
                      scale.s(4),
                      scale.s(16),
                      scale.s(12),
                    ),
                    child: Text(
                      'What flavor are you in the mood for?',
                      style: TextStyle(
                        fontSize: scale.fs(13),
                        color: AppColors.text3,
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _FlavorChipRow(
                    active: _activeFlavor,
                    onSelect: _selectFlavor,
                    scale: scale,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      scale.s(16),
                      scale.s(16),
                      scale.s(16),
                      0,
                    ),
                    child: _AskSavorAiCard(scale: scale),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      scale.s(16),
                      scale.s(20),
                      scale.s(16),
                      scale.s(2),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Featured near you',
                            style: TextStyle(
                              fontSize: scale.fs(17),
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.go(AppRoutes.search),
                          child: Text(
                            'See all',
                            style: TextStyle(
                              fontSize: scale.fs(12),
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: scale.s(16),
                      right: scale.s(16),
                      bottom: scale.s(8),
                    ),
                    child: Text(
                      'Hand-picked for you',
                      style: TextStyle(
                        fontSize: scale.fs(12),
                        color: AppColors.text3,
                      ),
                    ),
                  ),
                ),
                _body(state, scale,
                    context.watch<FavoritesBloc>().state.ids),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: scale.s(110) +
                        MediaQuery.of(context).padding.bottom,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _body(DiscoveryState state, Scaling scale, Set<String> favsIds) {
    // Loading skeleton
    if (state.status == DiscoveryStatus.loading && state.restaurants.isEmpty) {
      return SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
        sliver: const SliverToBoxAdapter(
          child: Column(
            children: [
              LoadingShimmer(height: 240),
              SizedBox(height: 14),
              LoadingShimmer(height: 240),
            ],
          ),
        ),
      );
    }

    // API error
    if (state.status == DiscoveryStatus.error) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorState(
          message: state.errorMessage,
          onRetry: () => context
              .read<DiscoveryBloc>()
              .add(DiscoveryHomeRequested(cuisine: _activeFlavor)),
        ),
      );
    }

    // API succeeded but returned no restaurants
    if (state.restaurants.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: Icons.store_outlined,
          title: 'No restaurants near you',
          message: 'Try a different area or check back later.',
          actionLabel: _activeFlavor != null ? 'Reset filter' : null,
          onAction: _activeFlavor != null ? () => _selectFlavor(null) : null,
        ),
      );
    }

    // Real data
    return SliverList.builder(
      itemCount: state.restaurants.length,
      itemBuilder: (_, i) => Padding(
        padding: EdgeInsets.fromLTRB(
          scale.s(16),
          scale.s(6),
          scale.s(16),
          scale.s(8),
        ),
        child: RestaurantCard(
          restaurant: state.restaurants[i],
          discountText: i == 0 ? '20% OFF' : null,
          saved: favsIds.contains(state.restaurants[i].id),
          onToggleSave: () => context.read<FavoritesBloc>().add(
                FavoritesToggleRequested(state.restaurants[i].id),
              ),
          onTap: () =>
              context.push(AppRoutes.restaurant(state.restaurants[i].id)),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.scale});
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final state = context.watch<ProfileBloc>().state;
    final addrLabel = state.addresses.isNotEmpty
        ? (state.addresses.first.label.isNotEmpty
            ? state.addresses.first.label
            : state.addresses.first.address)
        : 'Select address';
    return Container(
      padding: EdgeInsets.fromLTRB(
        scale.s(16),
        topInset + scale.s(8),
        scale.s(16),
        scale.s(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => context.push(AppRoutes.addresses),
              child: Row(
                children: [
                  Icon(Icons.location_on,
                      size: scale.s(20), color: AppColors.primary),
                  SizedBox(width: scale.s(8)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Delivery to',
                          style: TextStyle(
                            fontSize: scale.fs(11),
                            color: AppColors.text3,
                            height: 1.2,
                          ),
                        ),
                        Text(
                          addrLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: scale.fs(13),
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.expand_more,
                      size: scale.s(18), color: AppColors.text3),
                ],
              ),
            ),
          ),
          SizedBox(width: scale.s(12)),
          _BellButton(scale: scale),
        ],
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.scale});
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Notifications',
      button: true,
      child: GestureDetector(
        onTap: () => context.push(AppRoutes.notifications),
        behavior: HitTestBehavior.opaque,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: scale.s(34),
              height: scale.s(34),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(Icons.notifications_outlined,
                  size: scale.s(18), color: AppColors.text),
            ),
            Positioned(
              right: 2,
              top: 2,
              child: Container(
                width: scale.s(8),
                height: scale.s(8),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlavorChipRow extends StatelessWidget {
  const _FlavorChipRow({
    required this.active,
    required this.onSelect,
    required this.scale,
  });
  final String? active;
  final ValueChanged<String?> onSelect;
  final Scaling scale;

  static const _flavors = <(String emoji, String label, String tag)>[
    ('🌶', 'Spicy', 'spicy'),
    ('🥶', 'Cold', 'cold'),
    ('🥗', 'Light', 'light'),
    ('🍔', 'Indulgent', 'indulgent'),
    ('🍋', 'Citrusy', 'citrusy'),
    ('🍰', 'Sweet', 'sweet'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: scale.s(38),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
        itemCount: _flavors.length,
        separatorBuilder: (_, __) => SizedBox(width: scale.s(8)),
        itemBuilder: (_, i) {
          final f = _flavors[i];
          final selected = active == f.$3;
          return AuChip(
            label: f.$2,
            selected: selected,
            leading: Text(f.$1, style: TextStyle(fontSize: scale.fs(13))),
            onTap: () => onSelect(selected ? null : f.$3),
          );
        },
      ),
    );
  }
}

class _AskSavorAiCard extends StatelessWidget {
  const _AskSavorAiCard({required this.scale});
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.savorAi),
      child: Container(
        height: scale.s(96),
        padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(scale.s(16)),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2A1810), Color(0xFF1A0E08)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -scale.s(10),
              top: -scale.s(10),
              child: Container(
                width: scale.s(120),
                height: scale.s(120),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.25),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Row(
              children: [
                AIBadge(size: scale.s(36)),
                SizedBox(width: scale.s(14)),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ask Savor-AI',
                        style: TextStyle(
                          fontSize: scale.fs(15),
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      SizedBox(height: scale.s(4)),
                      Text(
                        '"Spicy ramen under \$15" →',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: scale.fs(12),
                          color: AppColors.text3,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward,
                    color: AppColors.primary, size: scale.s(20)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _firstName(BuildContext context) {
  final state = context.select<ProfileBloc, ProfileState>((b) => b.state);
  final full = state.profile?.fullName ?? '';
  if (full.isEmpty) return 'there';
  return full.split(RegExp(r'\s+')).first;
}

