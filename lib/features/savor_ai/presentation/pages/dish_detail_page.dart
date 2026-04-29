import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/ai_badge.dart';
import '../../../../core/widgets/back_arrow.dart';
import '../../../../core/widgets/circle_btn.dart';
import '../../../../core/widgets/flavor_radar.dart';
import '../../../../core/widgets/match_pill.dart';
import '../../../restaurant/data/models/menu_item.dart';
import '../../../restaurant/presentation/bloc/cart_bloc.dart';
import '../../data/models/dish_match.dart';
import '../../data/models/flavor_profile.dart';
import '../../data/repositories/savor_ai_repository.dart';

class DishDetailPage extends StatefulWidget {
  const DishDetailPage({
    super.key,
    required this.dishId,
    required this.repository,
  });
  final String dishId;
  final SavorAiRepository repository;

  @override
  State<DishDetailPage> createState() => _DishDetailPageState();
}

class _DishDetailPageState extends State<DishDetailPage> {
  DishMatch? _dish;
  int _qty = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final d = await widget.repository.dish(widget.dishId);
    if (mounted) setState(() => _dish = d);
  }

  void _addToCart() {
    final d = _dish;
    if (d == null) return;
    final synthetic = MenuItem(
      id: d.id,
      restaurantId: d.restaurantId,
      name: d.name,
      basePrice: d.priceDollars,
      imageUrl: d.imageUrl,
    );
    context.read<CartBloc>().add(
          CartItemAdded(
            item: synthetic,
            restaurantId: d.restaurantId,
            quantity: _qty,
          ),
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final d = _dish;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: d == null
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              top: false,
              child: Column(
                children: [
                  _Hero(dish: d),
                  Expanded(child: _Body(dish: d)),
                  _Footer(
                    dish: d,
                    qty: _qty,
                    onInc: () => setState(() => _qty += 1),
                    onDec: () =>
                        setState(() => _qty = (_qty - 1).clamp(1, 99)),
                    onAdd: _addToCart,
                  ),
                ],
              ),
            ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.dish});
  final DishMatch dish;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.2, 0.0),
                  colors: [Color(0xFFF5A282), Color(0xFF8A4D2E)],
                  stops: [0.0, 0.7],
                ),
              ),
              alignment: Alignment.center,
              child: Text(dish.emoji,
                  style: const TextStyle(fontSize: 130)),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.5),
                  ],
                  stops: const [0.3, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
              child: Row(
                children: const [
                  BackArrow(light: true),
                  Spacer(),
                  CircleBtn(child: Icon(Icons.favorite_border)),
                  SizedBox(width: 8),
                  CircleBtn(child: Icon(Icons.share, size: 16)),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            right: 14,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AIBadge(size: 14),
                  const SizedBox(width: 6),
                  Text(
                    '${dish.matchPct}% match',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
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

class _Body extends StatelessWidget {
  const _Body({required this.dish});
  final DishMatch dish;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dish.name,
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.text)),
                  const SizedBox(height: 4),
                  Text(
                    '${dish.restaurantName} · ${dish.prepMinutes} min',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.text3),
                  ),
                ],
              ),
            ),
            Text('\$${dish.priceDollars.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                )),
            const SizedBox(width: 8),
            MatchPill(pct: dish.matchPct),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.hairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  AIBadge(size: 20),
                  SizedBox(width: 8),
                  Text('Why Savor-AI picked this',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      )),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                dish.description.isNotEmpty
                    ? dish.description
                    : 'You asked for citrus + light protein. The flavor profile fits your taste preferences.',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.text2,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text('Flavor profile',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            )),
        const SizedBox(height: 12),
        if (dish.flavor != null)
          Center(
            child: FlavorRadar(
              axes: const ['Umami', 'Sweet', 'Sour', 'Salty', 'Spicy', 'Rich'],
              values: _values(dish.flavor!),
              size: 220,
            ),
          ),
        const SizedBox(height: 18),
        if (dish.tags.isNotEmpty) ...[
          const Text('Highlights',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              )),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final t in dish.tags)
                Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    t,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text2,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  static List<double> _values(FlavorProfile f) =>
      [f.umami, f.sweet, f.sour, f.salty, f.spicy, f.rich];
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.dish,
    required this.qty,
    required this.onInc,
    required this.onDec,
    required this.onAdd,
  });
  final DishMatch dish;
  final int qty;
  final VoidCallback onInc;
  final VoidCallback onDec;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: AppColors.bg,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: Row(
        children: [
          Container(
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.hairline),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: onDec,
                  icon: const Icon(Icons.remove, color: AppColors.text),
                ),
                SizedBox(
                  width: 26,
                  child: Text(
                    '$qty',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onInc,
                  icon: const Icon(Icons.add, color: AppColors.primary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SizedBox(
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                onPressed: onAdd,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Add to cart',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        )),
                    Text(
                      '\$${(dish.priceDollars * qty).toStringAsFixed(2)} →',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
