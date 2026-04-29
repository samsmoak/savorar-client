import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/match_pill.dart';
import '../../../restaurant/data/models/menu_item.dart';
import '../../../restaurant/presentation/bloc/cart_bloc.dart';
import '../../data/models/dish_match.dart';

class VectorDishCard extends StatelessWidget {
  const VectorDishCard({
    super.key,
    required this.dish,
    required this.compareMode,
    required this.selected,
    required this.onCompareTap,
  });

  final DishMatch dish;
  final bool compareMode;
  final bool selected;
  final VoidCallback onCompareTap;

  @override
  Widget build(BuildContext context) {
    final qty = context.select<CartBloc, int>(
      (b) => b.state.lines
          .where((l) => l.menuItemId == dish.id)
          .fold(0, (s, l) => s + l.quantity),
    );

    return GestureDetector(
      onTap: compareMode
          ? onCompareTap
          : () => context.push(AppRoutes.savorAiDish(dish.id)),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 100,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: RadialGradient(
                          colors: [Color(0xFFC64A2A), Color(0xFF2A1810)],
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(dish.emoji,
                          style: const TextStyle(fontSize: 50)),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: MatchPill(pct: dish.matchPct),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: onCompareTap,
                      child: Container(
                        width: compareMode ? 24 : 26,
                        height: compareMode ? 24 : 26,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          color: selected
                              ? AppColors.primary
                              : Colors.black.withValues(alpha: 0.5),
                          border: !selected && compareMode
                              ? Border.all(
                                  color: Colors.white.withValues(alpha: 0.6),
                                  width: 1.5,
                                )
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: selected
                            ? const Icon(Icons.check,
                                color: Colors.white, size: 14)
                            : const Icon(Icons.compare_arrows,
                                color: Colors.white, size: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dish.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  Text(
                    dish.restaurantName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.text3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final t in dish.tags)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.surface2,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            t,
                            style: const TextStyle(
                              fontSize: 9,
                              color: AppColors.text2,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${dish.priceDollars.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.text,
                        ),
                      ),
                      qty > 0
                          ? _CardStepper(
                              qty: qty,
                              onInc: () => _addToCart(context, dish),
                              onDec: () => _decFromCart(context, dish),
                            )
                          : _AddBtn(onTap: () => _addToCart(context, dish)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void _addToCart(BuildContext context, DishMatch dish) {
    final synthetic = MenuItem(
      id: dish.id,
      restaurantId: dish.restaurantId,
      name: dish.name,
      basePrice: dish.priceDollars,
      imageUrl: dish.imageUrl,
    );
    context.read<CartBloc>().add(
          CartItemAdded(
            item: synthetic,
            restaurantId: dish.restaurantId,
          ),
        );
  }

  static void _decFromCart(BuildContext context, DishMatch dish) {
    final cart = context.read<CartBloc>().state;
    final line = cart.lines.firstWhere(
      (l) => l.menuItemId == dish.id,
      orElse: () => cart.lines.first,
    );
    context.read<CartBloc>().add(CartLineDecremented(line.key));
  }
}

class _AddBtn extends StatelessWidget {
  const _AddBtn({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.add, color: Colors.white, size: 12),
            SizedBox(width: 4),
            Text('Add',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                )),
          ],
        ),
      ),
    );
  }
}

class _CardStepper extends StatelessWidget {
  const _CardStepper(
      {required this.qty, required this.onInc, required this.onDec});
  final int qty;
  final VoidCallback onInc;
  final VoidCallback onDec;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onDec,
            child: const SizedBox(
              width: 26,
              height: 28,
              child: Icon(Icons.remove, color: Colors.white, size: 13),
            ),
          ),
          SizedBox(
            width: 16,
            child: Text(
              '$qty',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          GestureDetector(
            onTap: onInc,
            child: const SizedBox(
              width: 26,
              height: 28,
              child: Icon(Icons.add, color: Colors.white, size: 14),
            ),
          ),
        ],
      ),
    );
  }
}
