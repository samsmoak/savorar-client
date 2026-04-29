import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/circle_btn.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../../../favorites/presentation/bloc/favorites_bloc.dart';
import '../../data/models/menu_item.dart';
import '../bloc/cart_bloc.dart';
import '../bloc/restaurant_bloc.dart';
import '../widgets/menu_item_row.dart';
import 'customize_sheet.dart';

/// Savorar restaurant detail screen.
class RestaurantDetailPage extends StatefulWidget {
  const RestaurantDetailPage({super.key, required this.restaurantId});
  final String restaurantId;

  @override
  State<RestaurantDetailPage> createState() => _RestaurantDetailPageState();
}

class _RestaurantDetailPageState extends State<RestaurantDetailPage> {
  String? _activeCategoryId;
  bool _showSearch = false;
  String _query = '';

  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final ScrollController _stripScroll = ScrollController();
  final Map<String, GlobalKey> _categoryKeys = {};
  final Map<String, GlobalKey> _chipKeys = {};
  bool _userScrolling = false;

  @override
  void initState() {
    super.initState();
    context
        .read<RestaurantBloc>()
        .add(RestaurantLoadRequested(widget.restaurantId));
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _stripScroll.dispose();
    super.dispose();
  }

  GlobalKey _keyFor(Map<String, GlobalKey> m, String id) =>
      m.putIfAbsent(id, () => GlobalKey());

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (!_userScrolling) return;
    // Pick the category whose header sits closest below the sticky strip.
    const stickyLine = 220.0; // hero ~200 + strip ~56 minus safe slack
    String? best;
    double bestDist = double.infinity;
    _categoryKeys.forEach((id, key) {
      final ctx = key.currentContext;
      if (ctx == null) return;
      final box = ctx.findRenderObject();
      if (box is! RenderBox) return;
      final dy = box.localToGlobal(Offset.zero).dy;
      // Distance below the sticky line; if the section is above it,
      // make the distance positive but small (still highlight while scrolling
      // past it).
      final dist = (dy - stickyLine).abs();
      if (dy <= stickyLine + 80 && dist < bestDist) {
        bestDist = dist;
        best = id;
      }
    });
    if (best != null && best != _activeCategoryId) {
      setState(() => _activeCategoryId = best);
      _ensureChipVisible(best!);
    }
  }

  void _ensureChipVisible(String id) {
    final ctx = _chipKeys[id]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      alignment: 0.5,
    );
  }

  void _onChipTap(String id) {
    setState(() => _activeCategoryId = id);
    _userScrolling = false; // Suppress scroll-driven highlight.
    final ctx = _categoryKeys[id]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        alignment: 0.0,
      );
    }
    _ensureChipVisible(id);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 350), () {
        if (mounted) _userScrolling = true;
      });
    });
  }

  void _addItem(MenuItem item) {
    if (item.sizes.length > 1 || item.extras.isNotEmpty) {
      showCustomizeSheet(
        context,
        item: item,
        restaurantId: widget.restaurantId,
      );
      return;
    }
    context.read<CartBloc>().add(
          CartItemAdded(
            item: item,
            restaurantId: widget.restaurantId,
            size: item.defaultSize,
          ),
        );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Added ${item.name}'),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  List<dynamic> _filterCategories(List<dynamic> categories) {
    if (_query.trim().isEmpty) return categories;
    final q = _query.toLowerCase().trim();
    final out = <dynamic>[];
    for (final cat in categories) {
      final filtered = (cat.items as List<MenuItem>)
          .where((m) =>
              m.name.toLowerCase().contains(q) ||
              m.description.toLowerCase().contains(q))
          .toList();
      if (filtered.isEmpty) continue;
      out.add(_FilteredCat(id: cat.id, name: cat.name, items: filtered));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: NotificationListener<UserScrollNotification>(
        onNotification: (n) {
          if (n.direction != ScrollDirection.idle) {
            _userScrolling = true;
          }
          return false;
        },
        child: BlocBuilder<RestaurantBloc, RestaurantState>(
          builder: (context, state) {
            if (state.status == RestaurantStatus.error &&
                state.restaurant == null) {
              return SafeArea(
                child: ErrorState(
                  message: state.errorMessage,
                  onRetry: () => context
                      .read<RestaurantBloc>()
                      .add(RestaurantLoadRequested(widget.restaurantId)),
                ),
              );
            }
            if (state.restaurant == null) {
              return const SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      LoadingShimmer(height: 200),
                      SizedBox(height: 18),
                      LoadingShimmer(height: 96),
                      SizedBox(height: 14),
                      LoadingShimmer(height: 96),
                    ],
                  ),
                ),
              );
            }
            final restaurant = state.restaurant!;
            final categories = _filterCategories(state.categories);
            final activeId = _activeCategoryId ??
                (categories.isNotEmpty ? categories.first.id : null);

            return Stack(
              children: [
                CustomScrollView(
                  controller: _scroll,
                  slivers: [
                    // Hero
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 220,
                        child: Stack(
                          children: [
                            Positioned.fill(child: _Hero(url: restaurant.logoUrl)),
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withValues(alpha: 0.45),
                                      Colors.transparent,
                                      Colors.transparent,
                                      AppColors.bg,
                                    ],
                                    stops: const [0.0, 0.3, 0.55, 1.0],
                                  ),
                                ),
                              ),
                            ),
                            SafeArea(
                              child: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(12, 0, 12, 0),
                                child: Row(
                                  children: [
                                    CircleBtn(
                                      onTap: () => context.pop(),
                                      child: const Icon(
                                          Icons.arrow_back_ios_new),
                                    ),
                                    const Spacer(),
                                    CircleBtn(
                                      onTap: () => setState(
                                          () => _showSearch = !_showSearch),
                                      child: Icon(_showSearch
                                          ? Icons.close
                                          : Icons.search),
                                    ),
                                    const SizedBox(width: 8),
                                    BlocBuilder<FavoritesBloc, FavoritesState>(
                                      builder: (context, favsState) {
                                        final isFaved = favsState.isFavorited(
                                            widget.restaurantId);
                                        return CircleBtn(
                                          onTap: () => context
                                              .read<FavoritesBloc>()
                                              .add(FavoritesToggleRequested(
                                                  widget.restaurantId)),
                                          color: isFaved
                                              ? AppColors.primary
                                                  .withValues(alpha: 0.85)
                                              : Colors.black
                                                  .withValues(alpha: 0.5),
                                          child: Icon(
                                            isFaved
                                                ? Icons.favorite
                                                : Icons.favorite_border,
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Header info
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Transform.translate(
                              offset: const Offset(0, -16),
                              child: Text(
                                restaurant.name,
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.text,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ),
                            if (restaurant.cuisineTags.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 0),
                                child: Text(
                                  restaurant.cuisineTags.join(' · '),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.text2,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 12),
                            _InfoChips(
                                restaurant: restaurant, isOpen: state.isOpen),
                            const SizedBox(height: 12),
                            _OfferBanner(),
                            const SizedBox(height: 14),
                            _Tabs(restaurantId: widget.restaurantId),
                          ],
                        ),
                      ),
                    ),
                    if (_showSearch)
                      SliverToBoxAdapter(
                        child: _MenuSearchBar(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() => _query = v),
                          onClear: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                        ),
                      ),
                    if (categories.isNotEmpty)
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _CategoryNavDelegate(
                          categories: categories,
                          activeId: activeId,
                          stripController: _stripScroll,
                          chipKeys: (id) => _keyFor(_chipKeys, id),
                          onSelect: _onChipTap,
                        ),
                      ),
                    if (categories.isEmpty)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(16, 40, 16, 0),
                          child: _EmptySearchState(),
                        ),
                      ),
                    for (final cat in categories) ...[
                      SliverToBoxAdapter(
                        child: Container(
                          key: _keyFor(_categoryKeys, cat.id),
                          padding:
                              const EdgeInsets.fromLTRB(16, 22, 16, 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cat.name,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.text,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${cat.items.length} item${cat.items.length == 1 ? '' : 's'}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.text3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverList.builder(
                        itemCount: cat.items.length,
                        itemBuilder: (_, i) => Padding(
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                          child: MenuItemRow(
                            item: cat.items[i],
                            restaurantId: widget.restaurantId,
                            onAdd: () => _addItem(cat.items[i]),
                          ),
                        ),
                      ),
                    ],
                    const SliverToBoxAdapter(child: SizedBox(height: 140)),
                  ],
                ),
                const Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: _BasketCta(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FilteredCat {
  _FilteredCat({required this.id, required this.name, required this.items});
  final String id;
  final String name;
  final List<MenuItem> items;
}

class _Hero extends StatelessWidget {
  const _Hero({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            colors: [Color(0xFFD6A02E), Color(0xFF8A5A1E), Color(0xFF2A1810)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        alignment: Alignment.center,
        child: const Text('🍛', style: TextStyle(fontSize: 100)),
      );
    }
    return CachedNetworkImage(imageUrl: url, fit: BoxFit.cover);
  }
}

class _InfoChips extends StatelessWidget {
  const _InfoChips({required this.restaurant, required this.isOpen});
  final dynamic restaurant;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final eta = restaurant.estimatedDeliveryTime > 0
        ? restaurant.estimatedDeliveryTime
        : restaurant.estimatedPickupTime;
    final chips = <Widget>[
      if (restaurant.averageRating > 0)
        _Chip(
          icon: '★',
          iconColor: AppColors.goldStar,
          label:
              '${restaurant.averageRating.toStringAsFixed(1)} (${_compact(restaurant.ratingCount)})',
        ),
      if (eta > 0) _Chip(icon: '🕒', label: '$eta min'),
      if (restaurant.distanceKm != null)
        _Chip(icon: '📍', label: '${restaurant.distanceKm!.toStringAsFixed(1)} km'),
      _Chip(icon: '🛵', label: '\$0 over \$7'),
      if (!isOpen)
        _Chip(icon: '🕒', label: 'Closed', iconColor: AppColors.primary),
    ];
    return Wrap(spacing: 8, runSpacing: 8, children: chips);
  }

  static String _compact(int n) {
    if (n < 1000) return '$n';
    if (n < 1000000) return '${(n / 1000).toStringAsFixed(0)}k+';
    return '${(n / 1000000).toStringAsFixed(1)}M';
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, this.iconColor});
  final String icon;
  final String label;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon,
              style: TextStyle(
                fontSize: 12,
                color: iconColor ?? AppColors.text2,
              )),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.text2,
              )),
        ],
      ),
    );
  }
}

class _OfferBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x66F06B62)),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: const Text('%',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                )),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '20% off',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  TextSpan(
                    text: ' · up to \$5 on orders over \$15',
                    style: TextStyle(
                      color: AppColors.text2,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.restaurantId});
  final String restaurantId;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.hairline)),
      ),
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Text('About',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.text3,
              )),
          const SizedBox(width: 18),
          GestureDetector(
            onTap: () =>
                context.push(AppRoutes.restaurantReviews(restaurantId)),
            child: const Text('Reviews · 4.5',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text3,
                )),
          ),
          const SizedBox(width: 18),
          const Text('Hours',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.text3,
              )),
        ],
      ),
    );
  }
}

class _CategoryNavDelegate extends SliverPersistentHeaderDelegate {
  _CategoryNavDelegate({
    required this.categories,
    required this.activeId,
    required this.stripController,
    required this.chipKeys,
    required this.onSelect,
  });

  final List<dynamic> categories;
  final String? activeId;
  final ScrollController stripController;
  final GlobalKey Function(String id) chipKeys;
  final ValueChanged<String> onSelect;

  @override
  double get minExtent => 60;
  @override
  double get maxExtent => 60;

  @override
  bool shouldRebuild(covariant _CategoryNavDelegate oldDelegate) =>
      oldDelegate.activeId != activeId ||
      oldDelegate.categories != categories;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bg,
        border: Border(bottom: BorderSide(color: AppColors.hairline)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: ListView.separated(
        controller: stripController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final c = categories[i];
          final selected = c.id == activeId;
          return GestureDetector(
            key: chipKeys(c.id),
            onTap: () => onSelect(c.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: selected
                      ? AppColors.primary
                      : AppColors.hairline,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                c.name,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.text2,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MenuSearchBar extends StatelessWidget {
  const _MenuSearchBar({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TextField(
        controller: controller,
        autofocus: true,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontSize: 14, color: AppColors.text),
        cursorColor: AppColors.primary,
        decoration: InputDecoration(
          hintText: 'Search this menu',
          prefixIcon:
              const Icon(Icons.search, size: 20, color: AppColors.text3),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close,
                      size: 18, color: AppColors.text3),
                  onPressed: onClear,
                  splashRadius: 18,
                ),
        ),
      ),
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        Icon(Icons.search_off, color: AppColors.text3, size: 40),
        SizedBox(height: 10),
        Text(
          'No items match your search',
          style: TextStyle(
              fontSize: 14,
              color: AppColors.text2,
              fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 4),
        Text(
          'Try a different word or browse the categories',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: AppColors.text3),
        ),
      ],
    );
  }
}

class _BasketCta extends StatelessWidget {
  const _BasketCta();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, cart) {
        if (cart.isEmpty) return const SizedBox.shrink();
        final restaurantId = cart.restaurantId!;
        return GestureDetector(
          onTap: () => context.push(AppRoutes.cart(restaurantId)),
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${cart.itemCount}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'View basket',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '\$${cart.subtotal.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
