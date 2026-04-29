import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/ai_badge.dart';
import '../../../../core/widgets/back_arrow.dart';
import '../../../../core/widgets/match_pill.dart';
import '../../../restaurant/data/models/menu_item.dart';
import '../../../restaurant/presentation/bloc/cart_bloc.dart';
import '../../data/models/dish_match.dart';
import '../bloc/savor_ai_search_bloc.dart';

class CompareDishesPage extends StatelessWidget {
  const CompareDishesPage({super.key});

  static const _accentA = AppColors.primary;
  static const _accentB = AppColors.aiBlue;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: BlocBuilder<SavorAiSearchBloc, SavorAiSearchState>(
          builder: (context, state) {
            if (state.selectedIds.length != 2) {
              return _NeedTwo(onBack: () => Navigator.of(context).pop());
            }
            final dishes = state.selectedIds
                .map((id) =>
                    state.matches.firstWhere((m) => m.id == id))
                .toList(growable: false);
            return Column(
              children: [
                _Header(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child:
                            _DishHeader(dish: dishes[0], accent: _accentA),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child:
                            _DishHeader(dish: dishes[1], accent: _accentB),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    children: [
                      _FlavorBars(a: dishes[0], b: dishes[1]),
                      const SizedBox(height: 12),
                      _QuickFacts(a: dishes[0], b: dishes[1]),
                      const SizedBox(height: 14),
                      _Verdict(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
                _Footer(dishes: dishes),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.hairline)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      child: Row(
        children: const [
          BackArrow(),
          SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Compare dishes',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    )),
                Text('2 of 2 selected',
                    style:
                        TextStyle(fontSize: 11, color: AppColors.text3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NeedTwo extends StatelessWidget {
  const _NeedTwo({required this.onBack});
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Pick 2 dishes to compare',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text)),
          const SizedBox(height: 12),
          ElevatedButton(
              onPressed: onBack, child: const Text('Back to results')),
        ],
      ),
    );
  }
}

class _DishHeader extends StatelessWidget {
  const _DishHeader({required this.dish, required this.accent});
  final DishMatch dish;
  final Color accent;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border(top: BorderSide(color: accent, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 80,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const RadialGradient(
                  colors: [Color(0xFFC64A2A), Color(0xFF2A1810)],
                ),
              ),
              alignment: Alignment.center,
              child:
                  Text(dish.emoji, style: const TextStyle(fontSize: 44)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            dish.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
              height: 1.2,
            ),
          ),
          Text(
            dish.restaurantName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: AppColors.text3),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '\$${dish.priceDollars.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
              MatchPill(pct: dish.matchPct),
            ],
          ),
        ],
      ),
    );
  }
}

class _FlavorBars extends StatelessWidget {
  const _FlavorBars({required this.a, required this.b});
  final DishMatch a, b;

  @override
  Widget build(BuildContext context) {
    final axes = const ['Umami', 'Sour', 'Spicy', 'Sweet', 'Rich'];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text('FLAVOR PROFILE',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text4,
                    letterSpacing: 1,
                  )),
              const Spacer(),
              _Legend(color: AppColors.primary, label: a.name.split(' ').first),
              const SizedBox(width: 10),
              _Legend(color: AppColors.aiBlue, label: b.name.split(' ').first),
            ],
          ),
          const SizedBox(height: 12),
          for (final ax in axes)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: _Bar(
                      value: _val(a, ax) / 10,
                      color: AppColors.primary,
                      alignRight: true,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 60,
                    child: Text(
                      ax,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.text3,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Bar(
                      value: _val(b, ax) / 10,
                      color: AppColors.aiBlue,
                      alignRight: false,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static double _val(DishMatch d, String axis) {
    final f = d.flavor;
    if (f == null) return 5;
    switch (axis) {
      case 'Umami':
        return f.umami;
      case 'Sour':
        return f.sour;
      case 'Spicy':
        return f.spicy;
      case 'Sweet':
        return f.sweet;
      case 'Rich':
        return f.rich;
      default:
        return 0;
    }
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(fontSize: 10, color: AppColors.text3)),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.value,
    required this.color,
    required this.alignRight,
  });
  final double value;
  final Color color;
  final bool alignRight;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 8,
      child: Align(
        alignment:
            alignRight ? Alignment.centerRight : Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: value.clamp(0.0, 1.0),
          child: Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickFacts extends StatelessWidget {
  const _QuickFacts({required this.a, required this.b});
  final DishMatch a, b;

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('PREP TIME', '${a.prepMinutes} min', '${b.prepMinutes} min'),
      ('DIETARY', a.dietary, b.dietary),
      ('SPICE', '${a.spice}/10', '${b.spice}/10'),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 80,
                    child: Text(
                      rows[i].$1,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.text4,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(rows[i].$2,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        )),
                  ),
                  Expanded(
                    child: Text(rows[i].$3,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        )),
                  ),
                ],
              ),
            ),
            if (i < rows.length - 1)
              const Divider(height: 1, color: AppColors.hairline),
          ],
        ],
      ),
    );
  }
}

class _Verdict extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          AIBadge(size: 24),
          SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Pick option A',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: ' if you want light + citrusy. '),
                  TextSpan(
                    text: 'Pick option B',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: " if you're hungrier and want something rich and warming."),
                ],
                style: TextStyle(
                    color: AppColors.text, fontSize: 13, height: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.dishes});
  final List<DishMatch> dishes;

  void _add(BuildContext context, DishMatch dish) {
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
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        duration: const Duration(seconds: 1),
        content: Text('Added ${dish.name}'),
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 48,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                      color: AppColors.primary, width: 1.5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _add(context, dishes[0]),
                child: Text(
                  '＋ ${dishes[0].name.split(' ').first}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                onPressed: () => _add(context, dishes[1]),
                child: Text(
                  '＋ ${dishes[1].name.split(' ').first}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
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
