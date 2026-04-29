import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/au_chip.dart';

/// Savorar "Filters" bottom sheet — design 13. Returns the selected filter
/// state via Navigator.pop.
class FiltersResult {
  const FiltersResult({
    required this.deliveryTime,
    required this.priceTiers,
    required this.dietary,
    required this.rating,
    required this.offers,
    required this.maxDistanceMi,
  });
  final String deliveryTime;
  final List<String> priceTiers;
  final List<String> dietary;
  final String rating;
  final List<String> offers;
  final double maxDistanceMi;
}

Future<FiltersResult?> showFiltersSheet(BuildContext context) {
  return showModalBottomSheet<FiltersResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _FiltersSheet(),
  );
}

class _FiltersSheet extends StatefulWidget {
  const _FiltersSheet();
  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  String _deliveryTime = 'Under 30 min';
  final Set<String> _priceTiers = {'\$\$', '\$\$\$'};
  final Set<String> _dietary = {'Halal'};
  String _rating = '4.5+';
  final Set<String> _offers = {};
  double _maxDistance = 6.0;

  void _toggle(Set<String> set, String v) {
    setState(() {
      if (set.contains(v)) {
        set.remove(v);
      } else {
        set.add(v);
      }
    });
  }

  void _clear() {
    setState(() {
      _deliveryTime = 'Any';
      _priceTiers.clear();
      _dietary.clear();
      _rating = 'Any';
      _offers.clear();
      _maxDistance = 10.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 80),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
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
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('Filters',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.text,
                        )),
                  ),
                  GestureDetector(
                    onTap: _clear,
                    child: const Text('Clear all',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        )),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.hairline),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                children: [
                  _Group(
                    title: 'Delivery time',
                    children: [
                      for (final t in ['Any', 'Under 30 min', 'Under 45 min'])
                        AuChip(
                          label: t,
                          selected: _deliveryTime == t,
                          onTap: () => setState(() => _deliveryTime = t),
                        ),
                    ],
                  ),
                  _Group(
                    title: 'Price',
                    children: [
                      for (final p in ['\$', '\$\$', '\$\$\$', '\$\$\$\$'])
                        AuChip(
                          label: p,
                          selected: _priceTiers.contains(p),
                          onTap: () => _toggle(_priceTiers, p),
                        ),
                    ],
                  ),
                  _Group(
                    title: 'Dietary',
                    children: [
                      for (final d in [
                        'Vegetarian',
                        'Vegan',
                        'Halal',
                        'Gluten-free',
                        'Kosher',
                        'Dairy-free',
                      ])
                        AuChip(
                          label: d,
                          selected: _dietary.contains(d),
                          onTap: () => _toggle(_dietary, d),
                        ),
                    ],
                  ),
                  _Group(
                    title: 'Rating',
                    children: [
                      for (final r in ['Any', '4.0+', '4.5+'])
                        AuChip(
                          label: r,
                          selected: _rating == r,
                          onTap: () => setState(() => _rating = r),
                        ),
                    ],
                  ),
                  _Group(
                    title: 'Offers',
                    children: [
                      for (final o in [
                        'Free delivery',
                        'Discount',
                        'New on Savorar',
                      ])
                        AuChip(
                          label: o,
                          selected: _offers.contains(o),
                          onTap: () => _toggle(_offers, o),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Max distance · ${_maxDistance.toStringAsFixed(1)} mi',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.primary,
                      inactiveTrackColor: AppColors.surface2,
                      thumbColor: Colors.white,
                      overlayShape: SliderComponentShape.noOverlay,
                      trackHeight: 4,
                    ),
                    child: Slider(
                      min: 0,
                      max: 10,
                      value: _maxDistance,
                      onChanged: (v) => setState(() => _maxDistance = v),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('0 mi',
                            style: TextStyle(
                                fontSize: 11, color: AppColors.text3)),
                        Text('10 mi',
                            style: TextStyle(
                                fontSize: 11, color: AppColors.text3)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.hairline)),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  onPressed: () => Navigator.of(context).pop(
                    FiltersResult(
                      deliveryTime: _deliveryTime,
                      priceTiers: _priceTiers.toList(),
                      dietary: _dietary.toList(),
                      rating: _rating,
                      offers: _offers.toList(),
                      maxDistanceMi: _maxDistance,
                    ),
                  ),
                  child: const Text(
                    'Show results',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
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

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              )),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: children),
        ],
      ),
    );
  }
}
