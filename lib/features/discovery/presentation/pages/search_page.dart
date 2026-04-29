import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_scaling.dart';
import '../../../../core/widgets/au_chip.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../bloc/discovery_bloc.dart';
import '../widgets/restaurant_card.dart';

/// 03 · Search per Implementation §2.3.
///
/// Three modes:
///   • Empty (no query) — Recent searches (persisted) + Browse by cuisine.
///   • Typing — debounced search dispatched to DiscoveryBloc.
///   • Results — real restaurant list from API.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.initialQuery});
  final String? initialQuery;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _debounce;
  String _query = '';
  final List<String> _activeFilters = [];
  List<String> _recents = [];

  static const _kRecentKey = 'savorar_recent_searches';
  static const _kMaxRecents = 5;

  static const _cuisines = <(String emoji, String label)>[
    ('🍔', 'American'),
    ('🍕', 'Italian'),
    ('🍜', 'Thai'),
    ('🍛', 'Indian'),
    ('🍣', 'Japanese'),
    ('🌮', 'Mexican'),
    ('🍲', 'Nigerian'),
    ('🥗', 'Healthy'),
  ];

  @override
  void initState() {
    super.initState();
    _loadRecents();
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _controller.text = widget.initialQuery!;
      _query = widget.initialQuery!;
      _runSearch(widget.initialQuery!);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _loadRecents() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _recents = prefs.getStringList(_kRecentKey) ?? []);
    }
  }

  Future<void> _saveRecent(String q) async {
    final prefs = await SharedPreferences.getInstance();
    final updated = [q, ..._recents.where((r) => r != q)]
        .take(_kMaxRecents)
        .toList();
    await prefs.setStringList(_kRecentKey, updated);
    if (mounted) setState(() => _recents = updated);
  }

  void _onChanged(String value) {
    setState(() => _query = value);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return;
      _runSearch(trimmed);
    });
  }

  void _runSearch(String q) {
    context.read<DiscoveryBloc>().add(DiscoverySearchRequested(query: q));
    _saveRecent(q);
  }

  void _toggleFilter(String filter) {
    setState(() {
      if (_activeFilters.contains(filter)) {
        _activeFilters.remove(filter);
      } else {
        _activeFilters.add(filter);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scale = Scaling.of(context);
    final topInset = MediaQuery.of(context).padding.top;
    final hasQuery = _query.trim().isNotEmpty;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              SizedBox(height: topInset + scale.s(8)),
              _SearchField(
                scale: scale,
                controller: _controller,
                focus: _focus,
                onChanged: _onChanged,
                onClear: () {
                  _controller.clear();
                  _onChanged('');
                },
              ),
              SizedBox(height: scale.s(12)),
              _FilterChipRow(
                scale: scale,
                activeFilters: _activeFilters,
                onToggle: _toggleFilter,
              ),
              SizedBox(height: scale.s(8)),
              Expanded(
                child: hasQuery
                    ? _ResultsView(scale: scale, query: _query)
                    : _EmptyView(
                        scale: scale,
                        recents: _recents,
                        cuisines: _cuisines,
                        onRecentTap: (q) {
                          _controller.text = q;
                          _onChanged(q);
                        },
                        onCuisineTap: (label) {
                          _controller.text = label;
                          _onChanged(label);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.scale,
    required this.controller,
    required this.focus,
    required this.onChanged,
    required this.onClear,
  });
  final Scaling scale;
  final TextEditingController controller;
  final FocusNode focus;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
      child: Container(
        height: scale.s(46),
        padding: EdgeInsets.symmetric(horizontal: scale.s(14)),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(scale.s(12)),
        ),
        child: Row(
          children: [
            Icon(Icons.search, size: scale.s(18), color: AppColors.text3),
            SizedBox(width: scale.s(10)),
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focus,
                onChanged: onChanged,
                style: TextStyle(fontSize: scale.fs(14), color: AppColors.text),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isCollapsed: true,
                  // contentPadding: zero keeps the text vertically
                  // centred inside the fixed-height container on iOS.
                  contentPadding: EdgeInsets.zero,
                  hintText: 'Search dishes, restaurants…',
                  hintStyle: TextStyle(
                    fontSize: scale.fs(14),
                    color: AppColors.text3,
                  ),
                ),
              ),
            ),
            if (controller.text.isNotEmpty)
              GestureDetector(
                onTap: onClear,
                child:
                    Icon(Icons.close, size: scale.s(18), color: AppColors.text3),
              )
            else
              Semantics(
                label: 'Voice search',
                button: true,
                child: GestureDetector(
                  onTap: () => context.push(AppRoutes.savorAi),
                  child: Icon(Icons.mic_none,
                      size: scale.s(20), color: AppColors.text2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipRow extends StatelessWidget {
  const _FilterChipRow({
    required this.scale,
    required this.activeFilters,
    required this.onToggle,
  });
  final Scaling scale;
  final List<String> activeFilters;
  final ValueChanged<String> onToggle;

  static const _filters = <(String, String)>[
    ('🎚 Filters', 'filters'),
    ('Free delivery', 'free'),
    ('Under 30 min', 'fast'),
    ('\$ Budget', 'budget'),
    ('⭐ 4.5+', 'rating'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: scale.s(38),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
        itemCount: _filters.length,
        separatorBuilder: (_, __) => SizedBox(width: scale.s(8)),
        itemBuilder: (_, i) {
          final f = _filters[i];
          final selected = activeFilters.contains(f.$2);
          return AuChip(
            label: f.$1,
            selected: selected,
            onTap: () => onToggle(f.$2),
          );
        },
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({
    required this.scale,
    required this.recents,
    required this.cuisines,
    required this.onRecentTap,
    required this.onCuisineTap,
  });
  final Scaling scale;
  final List<String> recents;
  final List<(String, String)> cuisines;
  final ValueChanged<String> onRecentTap;
  final ValueChanged<String> onCuisineTap;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
      children: [
        SizedBox(height: scale.s(8)),
        if (recents.isNotEmpty) ...[
          _SectionLabel(scale: scale, text: 'RECENT'),
          SizedBox(height: scale.s(4)),
          for (final r in recents)
            _RecentRow(scale: scale, label: r, onTap: () => onRecentTap(r)),
          SizedBox(height: scale.s(20)),
        ],
        _SectionLabel(scale: scale, text: 'BROWSE BY CUISINE'),
        SizedBox(height: scale.s(8)),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: scale.s(8),
          crossAxisSpacing: scale.s(8),
          childAspectRatio: 1.0,
          children: [
            for (final c in cuisines)
              _CuisineTile(
                scale: scale,
                emoji: c.$1,
                label: c.$2,
                onTap: () => onCuisineTap(c.$2),
              ),
          ],
        ),
        SizedBox(height: scale.s(40)),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.scale, required this.text});
  final Scaling scale;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: scale.fs(11),
        fontWeight: FontWeight.w700,
        color: AppColors.text4,
        letterSpacing: 1.0,
      ),
    );
  }
}

class _RecentRow extends StatelessWidget {
  const _RecentRow({
    required this.scale,
    required this.label,
    required this.onTap,
  });
  final Scaling scale;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: scale.s(48),
        child: Row(
          children: [
            Icon(Icons.access_time, size: scale.s(16), color: AppColors.text3),
            SizedBox(width: scale.s(12)),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: scale.fs(14),
                  fontWeight: FontWeight.w500,
                  color: AppColors.text,
                ),
              ),
            ),
            Icon(Icons.north_west, size: scale.s(16), color: AppColors.text3),
          ],
        ),
      ),
    );
  }
}

class _CuisineTile extends StatelessWidget {
  const _CuisineTile({
    required this.scale,
    required this.emoji,
    required this.label,
    required this.onTap,
  });
  final Scaling scale;
  final String emoji;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(scale.s(12)),
        ),
        padding: EdgeInsets.all(scale.s(8)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: TextStyle(fontSize: scale.fs(28))),
            SizedBox(height: scale.s(4)),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: scale.fs(12),
                fontWeight: FontWeight.w600,
                color: AppColors.text2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultsView extends StatelessWidget {
  const _ResultsView({required this.scale, required this.query});
  final Scaling scale;
  final String query;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DiscoveryBloc, DiscoveryState>(
      builder: (context, state) {
        // Show shimmer for loading AND for the initial idle state that exists
        // during the debounce window before the first search fires. Without
        // this check the empty-results message flashes for ~350 ms on every
        // first keystroke, which looks broken — especially on iOS.
        final isWaiting = state.status == DiscoveryStatus.loading ||
            (state.status == DiscoveryStatus.idle && state.restaurants.isEmpty);
        if (isWaiting) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
            child: const Column(
              children: [
                LoadingShimmer(height: 240),
                SizedBox(height: 14),
                LoadingShimmer(height: 240),
              ],
            ),
          );
        }
        if (state.restaurants.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(scale.s(24)),
              child: Text(
                'No restaurants matched "$query".',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: scale.fs(13),
                  color: AppColors.text3,
                ),
              ),
            ),
          );
        }
        return ListView.separated(
          padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
          itemCount: state.restaurants.length,
          separatorBuilder: (_, __) => SizedBox(height: scale.s(12)),
          itemBuilder: (_, i) {
            final r = state.restaurants[i];
            return RestaurantCard(
              restaurant: r,
              onTap: () => context.push(AppRoutes.restaurant(r.id)),
            );
          },
        );
      },
    );
  }
}
