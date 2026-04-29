import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_scaling.dart';
import '../../../../core/widgets/back_arrow.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../bloc/cart_bloc.dart';

/// 09 · Cart per Implementation §2.5.
///
/// Multi-restaurant cart: items group by restaurant, each group has its
/// own header, item rows with stepper, optional kitchen note, and a
/// subtotal row. Sticky footer shows total + Checkout CTA.
class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  String _deliveryMode = 'standard'; // standard | priority
  int _tipPercent = 10;
  String _promoCode = '';

  @override
  Widget build(BuildContext context) {
    final scale = Scaling.of(context);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) {
            if (state.isEmpty) {
              return Center(
                child: EmptyState(
                  title: "Your cart's empty",
                  icon: Icons.shopping_bag_outlined,
                  message: 'Browse restaurants to start an order.',
                  actionLabel: 'Browse',
                  onAction: () => context.go(AppRoutes.home),
                ),
              );
            }
            final groups = state.groupsByRestaurant;
            final summary = _summaryFor(state, _tipPercent, _deliveryMode);
            return Column(
              children: [
                _CartHeader(scale: scale),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                        scale.s(16), 0, scale.s(16), scale.s(16)),
                    children: [
                      _DeliveryStrip(scale: scale),
                      SizedBox(height: scale.s(14)),
                      for (final group in groups.values) ...[
                        _GroupCard(group: group, scale: scale),
                        SizedBox(height: scale.s(14)),
                      ],
                      _PromoInput(
                        scale: scale,
                        applied: _promoCode,
                        onChange: (v) => setState(() => _promoCode = v),
                      ),
                      SizedBox(height: scale.s(14)),
                      _OrderSummaryCard(
                        summary: summary,
                        scale: scale,
                        tip: _tipPercent,
                        onTip: (p) => setState(() => _tipPercent = p),
                      ),
                      SizedBox(height: scale.s(14)),
                      _DeliveryOptionStrip(
                        scale: scale,
                        mode: _deliveryMode,
                        onChange: (m) => setState(() => _deliveryMode = m),
                      ),
                    ],
                  ),
                ),
                _StickyFooter(scale: scale, total: summary.total),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Summary {
  const _Summary({
    required this.subtotal,
    required this.deliveryFee,
    required this.serviceFee,
    required this.tip,
    required this.tax,
    required this.discount,
    required this.total,
  });
  final double subtotal;
  final double deliveryFee;
  final double serviceFee;
  final double tip;
  final double tax;
  final double discount;
  final double total;
}

_Summary _summaryFor(CartState s, int tipPct, String mode) {
  final subtotal = s.subtotal;
  final delivery = mode == 'priority' ? 4.99 : 1.99;
  final service = subtotal * 0.05;
  final tip = subtotal * (tipPct / 100);
  final tax = subtotal * 0.08;
  const discount = 0.0;
  final total = subtotal + delivery + service + tip + tax - discount;
  return _Summary(
    subtotal: subtotal,
    deliveryFee: delivery,
    serviceFee: service,
    tip: tip,
    tax: tax,
    discount: discount,
    total: total,
  );
}

class _CartHeader extends StatelessWidget {
  const _CartHeader({required this.scale});
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          scale.s(16), scale.s(8), scale.s(16), scale.s(12)),
      child: Row(
        children: [
          const BackArrow(),
          Expanded(
            child: Center(
              child: Text(
                'Cart',
                style: TextStyle(
                  fontSize: scale.fs(17),
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ),
          ),
          Semantics(
            label: 'Clear cart',
            button: true,
            child: GestureDetector(
              onTap: () => _confirmClear(context),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(Icons.delete_outline,
                    size: scale.s(20), color: AppColors.text3),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void _confirmClear(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Clear cart?'),
        content: const Text('All items will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<CartBloc>().add(const CartCleared());
              Navigator.of(ctx).pop();
            },
            child: const Text('Clear',
                style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}

class _DeliveryStrip extends StatelessWidget {
  const _DeliveryStrip({required this.scale});
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProfileBloc>().state;
    final addr = state.addresses.isNotEmpty
        ? (state.addresses.first.label.isNotEmpty
            ? state.addresses.first.label
            : state.addresses.first.address)
        : 'Select address';
    return Container(
      height: scale.s(60),
      padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(scale.s(12)),
      ),
      child: Row(
        children: [
          Icon(Icons.location_on_outlined,
              size: scale.s(20), color: AppColors.primary),
          SizedBox(width: scale.s(12)),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Deliver to',
                  style: TextStyle(
                    fontSize: scale.fs(11),
                    color: AppColors.text3,
                  ),
                ),
                Text(
                  addr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: scale.fs(14),
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => context.push(AppRoutes.addresses),
            child: Text(
              'Change',
              style: TextStyle(
                fontSize: scale.fs(12),
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group, required this.scale});
  final CartGroup group;
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(scale.s(14)),
      child: Container(
        color: AppColors.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Group header.
            Container(
              height: scale.s(52),
              padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
              child: Row(
                children: [
                  Container(
                    width: scale.s(36),
                    height: scale.s(36),
                    decoration: BoxDecoration(
                      color: AppColors.surface2,
                      borderRadius: BorderRadius.circular(scale.s(8)),
                    ),
                    alignment: Alignment.center,
                    child: Text('🍽',
                        style: TextStyle(fontSize: scale.fs(18))),
                  ),
                  SizedBox(width: scale.s(12)),
                  Expanded(
                    child: Text(
                      _restaurantNameFor(group.restaurantId),
                      style: TextStyle(
                        fontSize: scale.fs(14),
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.push(
                        AppRoutes.restaurant(group.restaurantId)),
                    child: Text(
                      'View menu ›',
                      style: TextStyle(
                        fontSize: scale.fs(11),
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.hairline),
            // Item rows.
            for (final line in group.lines)
              _GroupLineRow(line: line, scale: scale),
            // Footer: note + subtotal.
            Padding(
              padding: EdgeInsets.fromLTRB(
                scale.s(16),
                scale.s(10),
                scale.s(16),
                scale.s(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    onChanged: (v) => context.read<CartBloc>().add(
                          CartGroupNoteChanged(
                            restaurantId: group.restaurantId,
                            note: v,
                          ),
                        ),
                    style: TextStyle(
                      fontSize: scale.fs(12),
                      color: AppColors.text,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: true,
                      fillColor: AppColors.surface2,
                      hintText: 'Add a note for the restaurant…',
                      hintStyle: TextStyle(
                        fontSize: scale.fs(12),
                        color: AppColors.text3,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: scale.s(12),
                        vertical: scale.s(10),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(scale.s(8)),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  SizedBox(height: scale.s(10)),
                  Row(
                    children: [
                      Text(
                        'Subtotal',
                        style: TextStyle(
                          fontSize: scale.fs(12),
                          color: AppColors.text3,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '\$${group.subtotal.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: scale.fs(14),
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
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

  static String _restaurantNameFor(String restaurantId) {
    // Backend exposes /v1/restaurants/{id} (see BACKEND_REQUIREMENTS.md);
    // until we cache restaurant metadata in the cart we pretty-print
    // the id so the user has *something* legible.
    final cleaned = restaurantId.replaceAll('r-', '').replaceAll('-', ' ');
    return cleaned
        .split(' ')
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1)}')
        .join(' ');
  }
}

class _GroupLineRow extends StatelessWidget {
  const _GroupLineRow({required this.line, required this.scale});
  final CartLine line;
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: scale.s(16),
        vertical: scale.s(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: scale.s(64),
            height: scale.s(64),
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(scale.s(10)),
            ),
            alignment: Alignment.center,
            child: Text('🍽', style: TextStyle(fontSize: scale.fs(28))),
          ),
          SizedBox(width: scale.s(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: scale.fs(14),
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                if (line.sizeName != null || line.extraNames.isNotEmpty) ...[
                  SizedBox(height: scale.s(2)),
                  Text(
                    [
                      if (line.sizeName != null) line.sizeName!,
                      ...line.extraNames,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: scale.fs(11),
                      color: AppColors.text3,
                    ),
                  ),
                ],
                SizedBox(height: scale.s(6)),
                Text(
                  '\$${line.lineTotal.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: scale.fs(14),
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: scale.s(10)),
          _Stepper(line: line, scale: scale),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.line, required this.scale});
  final CartLine line;
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: scale.s(100),
      height: scale.s(32),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              if (line.quantity > 1) {
                context.read<CartBloc>().add(CartLineDecremented(line.key));
              } else {
                _confirmRemove(context);
              }
            },
            child: SizedBox(
              width: scale.s(32),
              height: scale.s(32),
              child: Icon(Icons.remove,
                  size: scale.s(16), color: AppColors.text2),
            ),
          ),
          Text(
            '${line.quantity}',
            style: TextStyle(
              fontSize: scale.fs(14),
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          GestureDetector(
            onTap: () =>
                context.read<CartBloc>().add(CartLineIncremented(line.key)),
            child: Container(
              width: scale.s(32),
              height: scale.s(32),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
              ),
              alignment: Alignment.center,
              child: Icon(Icons.add, size: scale.s(16), color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmRemove(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Remove item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<CartBloc>().add(CartLineRemoved(line.key));
              Navigator.of(ctx).pop();
            },
            child: const Text('Remove',
                style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}

class _PromoInput extends StatelessWidget {
  const _PromoInput({
    required this.scale,
    required this.applied,
    required this.onChange,
  });
  final Scaling scale;
  final String applied;
  final ValueChanged<String> onChange;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: scale.s(52),
      padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(scale.s(12)),
      ),
      child: Row(
        children: [
          Icon(Icons.confirmation_number_outlined,
              size: scale.s(18), color: AppColors.text2),
          SizedBox(width: scale.s(12)),
          Expanded(
            child: Text(
              applied.isEmpty ? 'Apply promo or voucher' : applied,
              style: TextStyle(
                fontSize: scale.fs(13),
                fontWeight: applied.isEmpty
                    ? FontWeight.w500
                    : FontWeight.w700,
                color: applied.isEmpty ? AppColors.text2 : AppColors.text,
              ),
            ),
          ),
          GestureDetector(
            onTap: () async {
              final code = await _showPromoSheet(context);
              if (code != null && code.isNotEmpty) onChange(code);
            },
            child: Icon(Icons.chevron_right,
                size: scale.s(18), color: AppColors.text3),
          ),
        ],
      ),
    );
  }

  Future<String?> _showPromoSheet(BuildContext context) async {
    final controller = TextEditingController();
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheet) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(sheet).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Promo code',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Enter code',
                filled: true,
                fillColor: AppColors.surface,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.of(sheet).pop(controller.text.trim()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                ),
                child: const Text('Apply'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  const _OrderSummaryCard({
    required this.summary,
    required this.scale,
    required this.tip,
    required this.onTip,
  });
  final _Summary summary;
  final Scaling scale;
  final int tip;
  final ValueChanged<int> onTip;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, double value, {bool emphasis = false}) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: scale.s(3)),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: scale.fs(12),
                color: AppColors.text3,
              ),
            ),
            const Spacer(),
            Text(
              '\$${value.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: scale.fs(13),
                fontWeight:
                    emphasis ? FontWeight.w800 : FontWeight.w600,
                color: emphasis ? AppColors.primary2 : AppColors.text,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(scale.s(16)),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(scale.s(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row('Subtotal', summary.subtotal),
          row('Delivery fee', summary.deliveryFee),
          row('Service fee', summary.serviceFee),
          row('Tip', summary.tip),
          // Tip chips
          SizedBox(height: scale.s(6)),
          Wrap(
            spacing: scale.s(6),
            runSpacing: scale.s(6),
            children: [
              for (final pct in const [0, 10, 15, 20])
                _TipChip(
                  label: '$pct%',
                  selected: tip == pct,
                  onTap: () => onTip(pct),
                  scale: scale,
                ),
            ],
          ),
          SizedBox(height: scale.s(8)),
          row('Tax', summary.tax),
          if (summary.discount > 0) row('Discount', -summary.discount),
          const Divider(color: AppColors.hairline, height: 24),
          row('Total', summary.total, emphasis: true),
        ],
      ),
    );
  }
}

class _TipChip extends StatelessWidget {
  const _TipChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.scale,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: scale.s(28),
        padding: EdgeInsets.symmetric(horizontal: scale.s(12)),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface2,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: scale.fs(11),
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.text2,
          ),
        ),
      ),
    );
  }
}

class _DeliveryOptionStrip extends StatelessWidget {
  const _DeliveryOptionStrip({
    required this.scale,
    required this.mode,
    required this.onChange,
  });
  final Scaling scale;
  final String mode;
  final ValueChanged<String> onChange;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(scale.s(8)),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(scale.s(12)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Segment(
              scale: scale,
              title: 'Standard',
              subtitle: '25–35 min · Free',
              selected: mode == 'standard',
              onTap: () => onChange('standard'),
            ),
          ),
          SizedBox(width: scale.s(8)),
          Expanded(
            child: _Segment(
              scale: scale,
              title: 'Priority',
              subtitle: '15–20 min · +\$2.99',
              selected: mode == 'priority',
              onTap: () => onChange('priority'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.scale,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });
  final Scaling scale;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: EdgeInsets.symmetric(
          vertical: scale.s(10),
          horizontal: scale.s(12),
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : Colors.transparent,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.hairline,
          ),
          borderRadius: BorderRadius.circular(scale.s(10)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: scale.fs(13),
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.primary : AppColors.text,
              ),
            ),
            SizedBox(height: scale.s(2)),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: scale.fs(11),
                color: AppColors.text3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StickyFooter extends StatelessWidget {
  const _StickyFooter({required this.scale, required this.total});
  final Scaling scale;
  final double total;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(
        scale.s(16),
        scale.s(12),
        scale.s(16),
        bottomInset + scale.s(12),
      ),
      decoration: const BoxDecoration(
        color: AppColors.bg,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total',
                style: TextStyle(
                  fontSize: scale.fs(11),
                  color: AppColors.text3,
                ),
              ),
              Text(
                '\$${total.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: scale.fs(18),
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          SizedBox(width: scale.s(16)),
          Expanded(
            child: SizedBox(
              height: scale.s(52),
              child: ElevatedButton(
                onPressed: () => _proceed(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(scale.s(14)),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Checkout',
                      style: TextStyle(
                        fontSize: scale.fs(14),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: scale.s(6)),
                    const Icon(Icons.arrow_forward, size: 18),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _proceed(BuildContext context) {
    final cart = context.read<CartBloc>().state;
    final firstGroup = cart.groupsByRestaurant.keys.firstOrNull;
    if (firstGroup == null) return;
    // Existing checkout route is keyed by restaurant id (Stripe payment
    // intent is per-restaurant in the legacy flow). Multi-restaurant
    // orders will branch into the new /v1/orders endpoint when the
    // backend supports them — see BACKEND_REQUIREMENTS.md.
    context.push(AppRoutes.checkout(firstGroup));
  }
}
