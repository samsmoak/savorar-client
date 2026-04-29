import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_scaling.dart';
import '../../data/models/menu_item.dart';
import '../bloc/cart_bloc.dart';

/// Polished Savorar menu item card. Surface-tinted card with shadow, larger
/// image, in-card "+" affordance, and a quantity badge when the item is in
/// the cart.
class MenuItemRow extends StatelessWidget {
  const MenuItemRow({
    super.key,
    required this.item,
    required this.onAdd,
    this.restaurantId,
  });
  final MenuItem item;
  final VoidCallback onAdd;
  final String? restaurantId;

  @override
  Widget build(BuildContext context) {
    final scale = Scaling.of(context);
    final unavailable = !item.isAvailable;

    return BlocBuilder<CartBloc, CartState>(
      buildWhen: (a, b) => a.lines != b.lines,
      builder: (context, cart) {
        final qty = _quantityFor(cart, item);
        return Opacity(
          opacity: unavailable ? 0.55 : 1,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(scale.s(18)),
              border: Border.all(
                color: qty > 0
                    ? AppColors.primary.withValues(alpha: 0.45)
                    : AppColors.hairline,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            padding: EdgeInsets.fromLTRB(
                scale.s(14), scale.s(14), scale.s(14), scale.s(14)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (item.isFeatured)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: scale.s(8),
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '#1 MOST LOVED',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: scale.fs(10),
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          if (unavailable)
                            Container(
                              margin: EdgeInsets.only(
                                  left: item.isFeatured ? scale.s(6) : 0),
                              padding: EdgeInsets.symmetric(
                                horizontal: scale.s(8),
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface3,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'SOLD OUT',
                                style: TextStyle(
                                  color: AppColors.text2,
                                  fontSize: scale.fs(10),
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (item.isFeatured || unavailable)
                        SizedBox(height: scale.s(6)),
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: scale.fs(15),
                          fontWeight: FontWeight.w800,
                          color: AppColors.text,
                          letterSpacing: -0.2,
                        ),
                      ),
                      if (item.description.isNotEmpty) ...[
                        SizedBox(height: scale.s(4)),
                        Text(
                          item.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: scale.fs(12),
                            color: AppColors.text3,
                            height: 1.4,
                          ),
                        ),
                      ],
                      SizedBox(height: scale.s(10)),
                      Text(
                        '\$${item.basePrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: scale.fs(15),
                          fontWeight: FontWeight.w800,
                          color: AppColors.text,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: scale.s(12)),
                _ItemImage(
                  scale: scale,
                  item: item,
                  qty: qty,
                  onAdd: item.isAvailable ? onAdd : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static int _quantityFor(CartState cart, MenuItem item) {
    int total = 0;
    for (final line in cart.lines) {
      if (line.menuItemId == item.id) total += line.quantity;
    }
    return total;
  }
}

class _ItemImage extends StatelessWidget {
  const _ItemImage({
    required this.scale,
    required this.item,
    required this.qty,
    required this.onAdd,
  });
  final Scaling scale;
  final MenuItem item;
  final int qty;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final size = scale.s(96);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(scale.s(14)),
              child: item.imageUrl.isEmpty
                  ? Container(
                      decoration: const BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            Color(0xFFD6A050),
                            Color(0xFF4A3018),
                          ],
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text('🍛',
                          style: TextStyle(fontSize: scale.fs(50))),
                    )
                  : (item.isAvailable
                      ? CachedNetworkImage(
                          imageUrl: item.imageUrl,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => Container(
                            color: AppColors.surface2,
                            child: const Icon(Icons.fastfood,
                                color: AppColors.text3),
                          ),
                        )
                      : ColorFiltered(
                          colorFilter: const ColorFilter.matrix(<double>[
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0,      0,      0,      1, 0,
                          ]),
                          child: CachedNetworkImage(
                            imageUrl: item.imageUrl,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => Container(
                              color: AppColors.surface2,
                            ),
                          ),
                        )),
            ),
          ),
          // Subtle bottom-right vignette so the "+" disc reads cleanly.
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(scale.s(14)),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.18),
                    ],
                    stops: const [0.6, 1.0],
                  ),
                ),
              ),
            ),
          ),
          if (qty > 0)
            Positioned(
              top: scale.s(6),
              left: scale.s(6),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: scale.s(8),
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$qty in cart',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: scale.fs(10),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          Positioned(
            right: scale.s(6),
            bottom: scale.s(6),
            child: Semantics(
              label: 'Add ${item.name}',
              button: true,
              child: GestureDetector(
                onTap: onAdd,
                child: Container(
                  width: scale.s(34),
                  height: scale.s(34),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.add,
                    size: scale.s(20),
                    color: onAdd == null
                        ? AppColors.text3
                        : AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
