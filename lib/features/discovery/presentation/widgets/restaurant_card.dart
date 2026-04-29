import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_scaling.dart';
import '../../../restaurant/data/models/restaurant.dart';

/// Restaurant card per Implementation §2.2.
///
/// Anatomy (top to bottom):
///   • Hero image, height 160 (scaled)
///   • Top-left distance pill on blurred black
///   • Top-right heart button on blurred black
///   • Optional bottom-left discount ribbon
///   • Content: name + rating pill • cuisine row • tag chips wrap
class RestaurantCard extends StatelessWidget {
  const RestaurantCard({
    super.key,
    required this.restaurant,
    required this.onTap,
    this.discountText,
    this.saved = false,
    this.onToggleSave,
  });

  final Restaurant restaurant;
  final VoidCallback onTap;
  final String? discountText;
  final bool saved;
  final VoidCallback? onToggleSave;

  @override
  Widget build(BuildContext context) {
    final scale = Scaling.of(context);
    final eta = restaurant.estimatedDeliveryTime > 0
        ? restaurant.estimatedDeliveryTime
        : restaurant.estimatedPickupTime;
    final distance = restaurant.distanceKm != null
        ? '${restaurant.distanceKm!.toStringAsFixed(1)} mi'
        : null;
    final distancePill = [
      if (distance != null) '🚴 $distance',
      if (eta > 0) '$eta min',
    ].join(' · ');
    final cuisineLine = [
      if (restaurant.cuisineTags.isNotEmpty)
        restaurant.cuisineTags.first,
      _priceTier(restaurant),
      if (eta > 0) '${eta - 10}–$eta min',
    ].where((p) => p.trim().isNotEmpty).join(' · ');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(scale.s(16)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: scale.s(160),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _Hero(url: restaurant.logoUrl),
                  // Distance pill (top-left).
                  if (distancePill.isNotEmpty)
                    Positioned(
                      left: scale.s(12),
                      top: scale.s(12),
                      child: _BlurPill(
                        height: scale.s(28),
                        bg: Colors.black.withValues(alpha: 0.6),
                        child: Text(
                          distancePill,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: scale.fs(11),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  // Heart (top-right).
                  Positioned(
                    right: scale.s(12),
                    top: scale.s(12),
                    child: _HeartButton(
                      saved: saved,
                      size: scale.s(36),
                      onTap: onToggleSave,
                    ),
                  ),
                  // Discount ribbon (bottom-left).
                  if (discountText != null)
                    Positioned(
                      left: scale.s(12),
                      bottom: scale.s(12),
                      child: Container(
                        height: scale.s(26),
                        padding: EdgeInsets.symmetric(horizontal: scale.s(10)),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          discountText!,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: scale.fs(11),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                scale.s(14),
                scale.s(12),
                scale.s(14),
                scale.s(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          restaurant.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: scale.fs(16),
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                      if (restaurant.averageRating > 0)
                        _RatingPill(scale: scale, rating: restaurant.averageRating),
                    ],
                  ),
                  if (cuisineLine.isNotEmpty) ...[
                    SizedBox(height: scale.s(4)),
                    Text(
                      cuisineLine,
                      style: TextStyle(
                        fontSize: scale.fs(12),
                        color: AppColors.text3,
                      ),
                    ),
                  ],
                  if (restaurant.cuisineTags.length > 1 ||
                      restaurant.featured ||
                      restaurant.deliveryFee == 0) ...[
                    SizedBox(height: scale.s(8)),
                    Wrap(
                      spacing: scale.s(6),
                      runSpacing: scale.s(6),
                      children: [
                        if (restaurant.featured)
                          _TagChip(scale: scale, label: 'Popular'),
                        if (restaurant.deliveryFee == 0)
                          _TagChip(scale: scale, label: 'Free delivery'),
                        for (final tag in restaurant.cuisineTags.skip(1).take(2))
                          _TagChip(scale: scale, label: tag),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _priceTier(Restaurant r) {
    final fee = r.deliveryFee;
    if (fee >= 4) return r'$$$';
    if (fee >= 2) return r'$$';
    return r'$';
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return const _Placeholder();
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      errorWidget: (_, __, ___) => const _Placeholder(),
      placeholder: (_, __) => const _Placeholder(),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          colors: [Color(0xFFD6A02E), Color(0xFF8A5A1E), Color(0xFF2A1810)],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      alignment: Alignment.center,
      child: const Text('🍛', style: TextStyle(fontSize: 70)),
    );
  }
}

class _BlurPill extends StatelessWidget {
  const _BlurPill({required this.height, required this.bg, required this.child});
  final double height;
  final Color bg;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _HeartButton extends StatelessWidget {
  const _HeartButton({
    required this.saved,
    required this.size,
    required this.onTap,
  });
  final bool saved;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withValues(alpha: 0.5),
            ),
            child: Icon(
              saved ? Icons.favorite : Icons.favorite_border,
              size: size * 0.5,
              color: saved ? AppColors.primary : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _RatingPill extends StatelessWidget {
  const _RatingPill({required this.scale, required this.rating});
  final Scaling scale;
  final double rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: scale.s(26),
      padding: EdgeInsets.symmetric(horizontal: scale.s(8)),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(999),
      ),
      alignment: Alignment.center,
      child: Text(
        '⭐ ${rating.toStringAsFixed(1)}',
        style: TextStyle(
          fontSize: scale.fs(12),
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.scale, required this.label});
  final Scaling scale;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: scale.s(22),
      padding: EdgeInsets.symmetric(horizontal: scale.s(8)),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(6),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          fontSize: scale.fs(10),
          fontWeight: FontWeight.w600,
          color: AppColors.text2,
        ),
      ),
    );
  }
}
