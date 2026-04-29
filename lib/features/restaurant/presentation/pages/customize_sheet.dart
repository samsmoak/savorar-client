import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/menu_item.dart';
import '../bloc/cart_bloc.dart';

/// Savorar "Customize" bottom sheet (design 11).
/// Shows hero image, optional size group, optional add-ons, special-instructions
/// text area, and a sticky footer with quantity stepper + "Add to order" CTA.
Future<void> showCustomizeSheet(
  BuildContext context, {
  required MenuItem item,
  required String restaurantId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) {
      return BlocProvider.value(
        value: context.read<CartBloc>(),
        child: _CustomizeSheet(item: item, restaurantId: restaurantId),
      );
    },
  );
}

class _CustomizeSheet extends StatefulWidget {
  const _CustomizeSheet({required this.item, required this.restaurantId});
  final MenuItem item;
  final String restaurantId;

  @override
  State<_CustomizeSheet> createState() => _CustomizeSheetState();
}

class _CustomizeSheetState extends State<_CustomizeSheet> {
  late ItemSize? _size = widget.item.defaultSize;
  final Set<String> _extras = {};
  int _qty = 1;
  String _instructions = '';

  double get _unit {
    final base = widget.item.basePrice;
    final sizeMod = _size?.priceModifier ?? 0;
    final extraSum = widget.item.extras
        .where((e) => _extras.contains(e.id))
        .fold<double>(0, (s, e) => s + e.price);
    return base + sizeMod + extraSum;
  }

  void _add() {
    final extras = widget.item.extras
        .where((e) => _extras.contains(e.id))
        .toList(growable: false);
    context.read<CartBloc>().add(
          CartItemAdded(
            item: widget.item,
            restaurantId: widget.restaurantId,
            size: _size,
            extras: extras,
            specialInstructions: _instructions,
            quantity: _qty,
          ),
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(top: media.padding.top + 60),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.text3.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Hero
            SizedBox(
              height: 170,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const RadialGradient(
                          colors: [Color(0xFFC64A2A), Color(0xFF2A1810)],
                          stops: [0.0, 0.7],
                        ),
                        borderRadius: BorderRadius.circular(0),
                      ),
                      child: Center(
                        child: Text(
                          widget.item.imageUrl.isEmpty ? '🍛' : '🍛',
                          style: const TextStyle(fontSize: 100),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withValues(alpha: 0.5),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(Icons.close,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.item.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.text,
                        )),
                    if (widget.item.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(widget.item.description,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.text3,
                            height: 1.4,
                          )),
                    ],
                    if (widget.item.sizes.length > 1)
                      _OptionGroup(
                        title: 'Pick a size',
                        required: true,
                        radio: true,
                        children: [
                          for (final s in widget.item.sizes)
                            _OptionRow(
                              label: s.name,
                              price: s.priceModifier == 0
                                  ? '+\$0.00'
                                  : '+\$${s.priceModifier.toStringAsFixed(2)}',
                              selected: _size?.id == s.id,
                              isRadio: true,
                              onTap: () => setState(() => _size = s),
                            ),
                        ],
                      ),
                    if (widget.item.extras.isNotEmpty)
                      _OptionGroup(
                        title: 'Add-ons',
                        sub: 'Optional',
                        children: [
                          for (final e in widget.item.extras)
                            _OptionRow(
                              label: e.name,
                              price: e.price == 0
                                  ? ''
                                  : '+\$${e.price.toStringAsFixed(2)}',
                              selected: _extras.contains(e.id),
                              isRadio: false,
                              onTap: () => setState(() {
                                if (_extras.contains(e.id)) {
                                  _extras.remove(e.id);
                                } else {
                                  _extras.add(e.id);
                                }
                              }),
                            ),
                        ],
                      ),
                    const SizedBox(height: 18),
                    const Text('Special instructions',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        )),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.hairline),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: TextField(
                        minLines: 2,
                        maxLines: 4,
                        onChanged: (v) => _instructions = v,
                        cursorColor: AppColors.primary,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.text),
                        decoration: const InputDecoration(
                          hintText:
                              'e.g. less oil, no coriander, pack raita separately',
                          hintStyle: TextStyle(
                              fontSize: 13, color: AppColors.text3),
                          border: InputBorder.none,
                          isCollapsed: true,
                          filled: false,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: AppColors.bg,
                border: Border(top: BorderSide(color: AppColors.hairline)),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Row(
                children: [
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                          color: AppColors.primary, width: 1.5),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove,
                              color: AppColors.primary),
                          onPressed: () =>
                              setState(() => _qty = (_qty - 1).clamp(1, 99)),
                        ),
                        SizedBox(
                          width: 24,
                          child: Text(
                            '$_qty',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add,
                              color: AppColors.primary),
                          onPressed: () => setState(() => _qty += 1),
                        ),
                      ],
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
                              borderRadius: BorderRadius.circular(999)),
                          elevation: 0,
                          padding:
                              const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        onPressed: _add,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Add to order',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                )),
                            Text(
                              '\$${(_unit * _qty).toStringAsFixed(2)}',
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
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionGroup extends StatelessWidget {
  const _OptionGroup({
    required this.title,
    required this.children,
    this.sub,
    this.required = false,
    this.radio = false,
  });

  final String title;
  final List<Widget> children;
  final String? sub;
  // ignore: avoid_positional_boolean_parameters
  final bool required;
  // ignore: avoid_positional_boolean_parameters
  final bool radio;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    )),
              ),
              if (required)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text('REQUIRED',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      )),
                ),
            ],
          ),
          if (sub != null) ...[
            const SizedBox(height: 2),
            Text(sub!,
                style:
                    const TextStyle(fontSize: 11, color: AppColors.text3)),
          ],
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  children[i],
                  if (i < children.length - 1)
                    const Divider(height: 1, color: AppColors.hairline),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.label,
    required this.price,
    required this.selected,
    required this.isRadio,
    required this.onTap,
  });

  final String label;
  final String price;
  final bool selected;
  final bool isRadio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            if (isRadio)
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.text3,
                    width: 2,
                  ),
                ),
                alignment: Alignment.center,
                child: selected
                    ? Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                        ),
                      )
                    : null,
              )
            else
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.text3,
                    width: 2,
                  ),
                  color: selected ? AppColors.primary : Colors.transparent,
                ),
                child: selected
                    ? const Icon(Icons.check, color: Colors.white, size: 14)
                    : null,
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 14, color: AppColors.text)),
            ),
            if (price.isNotEmpty)
              Text(price,
                  style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.text3,
                      fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
