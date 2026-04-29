import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../routing/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_scaling.dart';
import '../../features/restaurant/data/models/restaurant.dart';
import '../../features/restaurant/presentation/bloc/cart_bloc.dart';
import '../../features/restaurant/presentation/bloc/restaurant_bloc.dart';

/// Site-wide floating cart bar (Implementation §4).
///
/// Sits above the bottom tab bar on Home / Search / Profile (and any
/// non-cart, non-AI screen). Hidden when the cart is empty or when the
/// user is already on a route that owns its own cart UI.
///
/// Collapsed: 60 tall, full-width minus 16, radius 14, primary bg.
/// Expanded: 60% viewport sheet showing items grouped per restaurant
/// with a "View cart" CTA.
///
/// Note: Batch 6 refactors `CartBloc` to multi-restaurant. Until then,
/// the bar groups by `line.restaurantId` (single group in practice).
class SavorarCartMinibar extends StatelessWidget {
  const SavorarCartMinibar({super.key, this.bottomOffset = 0});

  /// Extra padding from the bottom (e.g. above the tab bar). Pass the
  /// shell's tab-bar height + safe-area inset.
  final double bottomOffset;

  @override
  Widget build(BuildContext context) {
    final scale = Scaling.of(context);
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        // Always reserve a positioned slot — when the cart goes empty
        // we collapse to an invisible (but laid-out) child so the
        // Animated swap still runs cleanly on next add.
        Widget body;
        if (state.isEmpty) {
          body = const SizedBox.shrink();
        } else {
          final groups = _groupByRestaurant(state.lines);
          final latest = state.lines.last;
          body = _Bar(
            key: ValueKey('${state.itemCount}-${latest.key}'),
            scale: scale,
            itemCount: state.itemCount,
            latestItem: latest.name,
            restaurantCount: groups.length,
            onTap: () => _expand(context, state, groups),
          );
        }
        return Positioned(
          left: scale.s(16),
          right: scale.s(16),
          bottom: bottomOffset + scale.s(8),
          child: AnimatedSwitcher(
            duration: AppMotion.cartEnter,
            switchInCurve: AppMotion.curveStandard,
            switchOutCurve: AppMotion.curveStandard,
            transitionBuilder: (child, anim) => SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 1.4),
                end: Offset.zero,
              ).animate(anim),
              child: FadeTransition(opacity: anim, child: child),
            ),
            child: body,
          ),
        );
      },
    );
  }

  static Map<String, List<CartLine>> _groupByRestaurant(
      List<CartLine> lines) {
    final map = <String, List<CartLine>>{};
    for (final l in lines) {
      map.putIfAbsent(l.restaurantId, () => []).add(l);
    }
    return map;
  }

  static Future<void> _expand(
    BuildContext context,
    CartState state,
    Map<String, List<CartLine>> groups,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.bg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetCtx) => _ExpandedSheet(
        groups: groups,
        subtotal: state.subtotal,
        onClear: () {
          context.read<CartBloc>().add(const CartCleared());
          Navigator.of(sheetCtx).pop();
        },
        onCheckout: () {
          Navigator.of(sheetCtx).pop();
          final firstGroup = groups.entries.first.key;
          context.push(AppRoutes.cart(firstGroup));
        },
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    super.key,
    required this.scale,
    required this.itemCount,
    required this.latestItem,
    required this.restaurantCount,
    required this.onTap,
  });
  final Scaling scale;
  final int itemCount;
  final String latestItem;
  final int restaurantCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        height: scale.s(60),
        padding: EdgeInsets.symmetric(horizontal: scale.s(12)),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(scale.s(14)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: scale.s(28),
              height: scale.s(28),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.18),
              ),
              alignment: Alignment.center,
              child: Text(
                '$itemCount',
                style: TextStyle(
                  fontSize: scale.fs(13),
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(width: scale.s(12)),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Just added',
                    style: TextStyle(
                      fontSize: scale.fs(10),
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.8),
                      height: 1.2,
                    ),
                  ),
                  Text(
                    latestItem,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: scale.fs(13),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            if (restaurantCount > 1)
              Padding(
                padding: EdgeInsets.only(right: scale.s(6)),
                child: Text(
                  'From $restaurantCount restaurants',
                  style: TextStyle(
                    fontSize: scale.fs(11),
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ),
            Icon(Icons.expand_less,
                color: Colors.white, size: scale.s(20)),
          ],
        ),
      ),
    );
  }
}

class _ExpandedSheet extends StatelessWidget {
  const _ExpandedSheet({
    required this.groups,
    required this.subtotal,
    required this.onClear,
    required this.onCheckout,
  });

  final Map<String, List<CartLine>> groups;
  final double subtotal;
  final VoidCallback onClear;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final scale = Scaling.of(context);
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final maxH = MediaQuery.of(context).size.height * 0.6;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxH),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.bg,
          border: Border(top: BorderSide(color: AppColors.hairline)),
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: scale.s(8)),
            Container(
              width: scale.s(38),
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF666666),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: scale.s(14)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
              child: Row(
                children: [
                  Text(
                    'Your basket',
                    style: TextStyle(
                      fontSize: scale.fs(17),
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: onClear,
                    child: Text(
                      'Clear',
                      style: TextStyle(
                        fontSize: scale.fs(12),
                        fontWeight: FontWeight.w600,
                        color: AppColors.text3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: scale.s(8)),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
                children: [
                  for (final entry in groups.entries) ...[
                    _GroupHeader(
                      restaurantId: entry.key,
                      itemCount: entry.value.length,
                      scale: scale,
                    ),
                    for (final line in entry.value)
                      _LineRow(line: line, scale: scale),
                    SizedBox(height: scale.s(8)),
                  ],
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                scale.s(16),
                scale.s(8),
                scale.s(16),
                scale.s(12),
              ),
              child: SizedBox(
                height: scale.s(52),
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onCheckout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(scale.s(14)),
                    ),
                  ),
                  child: Text(
                    'View cart · \$${subtotal.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: scale.fs(14),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.restaurantId,
    required this.itemCount,
    required this.scale,
  });
  final String restaurantId;
  final int itemCount;
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    final restaurantBloc = _maybeRead<RestaurantBloc>(context);
    final Restaurant? r = restaurantBloc?.state.restaurant;
    final name = r?.id == restaurantId ? r?.name : null;
    return Container(
      height: scale.s(48),
      padding: EdgeInsets.symmetric(horizontal: scale.s(8)),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(scale.s(12))),
      ),
      child: Row(
        children: [
          Container(
            width: scale.s(32),
            height: scale.s(32),
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(scale.s(8)),
            ),
            alignment: Alignment.center,
            child: Text('🍽', style: TextStyle(fontSize: scale.fs(16))),
          ),
          SizedBox(width: scale.s(10)),
          Expanded(
            child: Text(
              name ?? 'Restaurant',
              style: TextStyle(
                fontSize: scale.fs(14),
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ),
          Text(
            '$itemCount items',
            style: TextStyle(
              fontSize: scale.fs(11),
              color: AppColors.text3,
            ),
          ),
        ],
      ),
    );
  }

  static T? _maybeRead<T>(BuildContext context) {
    try {
      return context.read<T>();
    } catch (_) {
      return null;
    }
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.line, required this.scale});
  final CartLine line;
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: scale.s(8),
        vertical: scale.s(8),
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: Row(
        children: [
          Container(
            width: scale.s(40),
            height: scale.s(40),
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(scale.s(8)),
            ),
            alignment: Alignment.center,
            child: Text('${line.quantity}×',
                style: TextStyle(
                  fontSize: scale.fs(12),
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                )),
          ),
          SizedBox(width: scale.s(10)),
          Expanded(
            child: Text(
              line.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: scale.fs(13),
                fontWeight: FontWeight.w500,
                color: AppColors.text,
              ),
            ),
          ),
          Text(
            '\$${line.lineTotal.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: scale.fs(13),
              fontWeight: FontWeight.w700,
              color: AppColors.text2,
            ),
          ),
        ],
      ),
    );
  }
}
