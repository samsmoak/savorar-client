import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/au_chip.dart';
import '../../../../core/widgets/back_arrow.dart';
import '../../../../core/widgets/savorar_header.dart';
import '../../data/models/taste_profile.dart';
import '../bloc/taste_profile_bloc.dart';

class TasteProfilePage extends StatefulWidget {
  const TasteProfilePage({super.key, this.onboarding = false});

  /// When true the page is being shown as part of the new-user
  /// onboarding wizard — Continue routes to /home instead of popping
  /// and the back arrow is hidden.
  final bool onboarding;

  @override
  State<TasteProfilePage> createState() => _TasteProfilePageState();
}

class _TasteProfilePageState extends State<TasteProfilePage> {
  static const _dietaryOpts = [
    '🥗 Vegetarian',
    '🌱 Vegan',
    '☪️ Halal',
    '✡️ Kosher',
    '🌾 Gluten-free',
    '🥛 Dairy-free',
    '🥜 No nuts',
    '🐟 Pescatarian',
  ];
  static const _cuisineOpts = [
    ('🍔', 'American'),
    ('🍕', 'Italian'),
    ('🍜', 'Thai'),
    ('🍛', 'Indian'),
    ('🍣', 'Japanese'),
    ('🌮', 'Mexican'),
    ('🥘', 'Spanish'),
    ('🍲', 'Nigerian'),
    ('🥟', 'Chinese'),
  ];
  static const _allergenOpts = [
    'Peanuts',
    'Tree nuts',
    'Shellfish',
    'Eggs',
    'Soy',
    'Wheat',
  ];

  @override
  void initState() {
    super.initState();
    context.read<TasteProfileBloc>().add(const TasteProfileLoadRequested());
  }

  void _toggleList(List<String> list, String item) {
    final next = list.contains(item)
        ? (List<String>.from(list)..remove(item))
        : ([...list, item]);
    final p = context.read<TasteProfileBloc>().state.profile;
    context.read<TasteProfileBloc>().add(
          TasteProfileChanged(
            _replace(p, item, next),
          ),
        );
  }

  TasteProfile _replace(TasteProfile p, String item, List<String> next) {
    if (_dietaryOpts.contains(item)) {
      return p.copyWith(dietary: next);
    }
    if (_cuisineOpts.any((c) => c.$2 == item)) {
      return p.copyWith(cuisines: next);
    }
    return p.copyWith(allergens: next);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocBuilder<TasteProfileBloc, TasteProfileState>(
        builder: (context, state) {
          final p = state.profile;
          return Column(
            children: [
              const SavorarHeader(
                bottomBorder: false,
                verticalPadding: 8,
                child: Row(
                  children: [
                    BackArrow(),
                    SizedBox(width: 8),
                    Expanded(
                        child: Text('Step 2 of 3',
                            style: TextStyle(
                                fontSize: 14,
                                color: AppColors.text3))),
                    Text('Skip',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.text3)),
                  ],
                ),
              ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Row(
                    children: [
                      for (var i = 1; i <= 3; i++) ...[
                        Expanded(
                          child: Container(
                            height: 3,
                            decoration: BoxDecoration(
                              color: i <= 2
                                  ? AppColors.primary
                                  : AppColors.surface2,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        if (i < 3) const SizedBox(width: 4),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                    children: [
                      const Text(
                        'Build your taste profile',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Savor-AI uses these to rank dishes for you. Change anytime.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.text3,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _Spice(
                        value: p.spice,
                        onChanged: (v) => context
                            .read<TasteProfileBloc>()
                            .add(TasteProfileChanged(
                                p.copyWith(spice: v.round()))),
                      ),
                      const SizedBox(height: 26),
                      const Text('Dietary',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          )),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final d in _dietaryOpts)
                            AuChip(
                              label: d,
                              selected: p.dietary.contains(d),
                              onTap: () => _toggleList(p.dietary, d),
                            ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      const Text('Cuisines you love',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          )),
                      const SizedBox(height: 4),
                      const Text('Pick 3 or more',
                          style: TextStyle(
                              fontSize: 11, color: AppColors.text3)),
                      const SizedBox(height: 10),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 1,
                        children: [
                          for (final c in _cuisineOpts)
                            _CuisineTile(
                              emoji: c.$1,
                              name: c.$2,
                              selected: p.cuisines.contains(c.$2),
                              onTap: () => _toggleList(p.cuisines, c.$2),
                            ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      const Text('Allergens to avoid',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          )),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final a in _allergenOpts)
                            AuChip(
                              label: a,
                              selected: p.allergens.contains(a),
                              onTap: () => _toggleList(p.allergens, a),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: const BoxDecoration(
                    border: Border(
                        top: BorderSide(color: AppColors.hairline)),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: const BorderSide(
                                  color: AppColors.hairline),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text(
                              'Back',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.text,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            onPressed: () {
                              context
                                  .read<TasteProfileBloc>()
                                  .add(const TasteProfileSaveRequested());
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(const SnackBar(
                                  duration: Duration(seconds: 1),
                                  content: Text('Taste profile saved'),
                                ));
                              if (widget.onboarding) {
                                // Stop the router redirecting back to
                                // onboarding once we land on /home.
                                if (getIt.isRegistered<AuthSignal>()) {
                                  getIt<AuthSignal>().consumeNewUserFlag();
                                }
                                context.go(AppRoutes.home);
                              } else {
                                Navigator.of(context).maybePop();
                              }
                            },
                            child: const Text(
                              'Continue →',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
      ),
    );
  }
}

class _Spice extends StatelessWidget {
  const _Spice({required this.value, required this.onChanged});
  final int value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Text('🌶 Spice tolerance',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                )),
            const Spacer(),
            Text('$value / 10',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                )),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.surface2,
            thumbColor: Colors.white,
            overlayShape: SliderComponentShape.noOverlay,
            trackHeight: 6,
          ),
          child: Slider(
            min: 0,
            max: 10,
            divisions: 10,
            value: value.toDouble(),
            onChanged: onChanged,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Mild',
                  style: TextStyle(fontSize: 10, color: AppColors.text3)),
              Text('Medium',
                  style: TextStyle(fontSize: 10, color: AppColors.text3)),
              Text('Hot',
                  style: TextStyle(fontSize: 10, color: AppColors.text3)),
              Text('Burning',
                  style: TextStyle(fontSize: 10, color: AppColors.text3)),
            ],
          ),
        ),
      ],
    );
  }
}

class _CuisineTile extends StatelessWidget {
  const _CuisineTile({
    required this.emoji,
    required this.name,
    required this.selected,
    required this.onTap,
  });
  final String emoji;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.surface,
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 4),
            Text(
              name,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.primary : AppColors.text2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
