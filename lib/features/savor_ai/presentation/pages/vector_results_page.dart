import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/ai_badge.dart';
import '../../../../core/widgets/au_chip.dart';
import '../../../../core/widgets/back_arrow.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../../../../core/widgets/savorar_header.dart';
import '../bloc/savor_ai_search_bloc.dart';
import '../widgets/vector_dish_card.dart';

class VectorResultsPage extends StatefulWidget {
  const VectorResultsPage({super.key});

  @override
  State<VectorResultsPage> createState() => _VectorResultsPageState();
}

class _VectorResultsPageState extends State<VectorResultsPage> {
  static const _filters = ['All', '🌶 Spicy', '🍋 Citrus', 'Under \$15', '< 30 min', '⭐ 4.5+'];

  @override
  void initState() {
    super.initState();
    final bloc = context.read<SavorAiSearchBloc>();
    if (bloc.state.matches.isEmpty) {
      bloc.add(const SavorAiSearchRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocBuilder<SavorAiSearchBloc, SavorAiSearchState>(
        builder: (context, state) {
          return Stack(
            children: [
              Column(
                children: [
                  _Header(state: state),
                  _Summary(state: state),
                  _FilterRow(
                    filters: _filters,
                    active: state.activeFilter,
                    onSelect: (f) => context
                        .read<SavorAiSearchBloc>()
                        .add(SavorAiSearchFilterSelected(f)),
                  ),
                  Expanded(
                    child: SafeArea(
                      top: false,
                      child: _ResultsBody(state: state),
                    ),
                  ),
                ],
              ),
              if (state.compareMode)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14 + MediaQuery.of(context).padding.bottom,
                  child: _CompareCta(state: state),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ResultsBody extends StatelessWidget {
  const _ResultsBody({required this.state});
  final SavorAiSearchState state;

  @override
  Widget build(BuildContext context) {
    if (state.busy && state.matches.isEmpty) {
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.66,
        ),
        itemCount: 4,
        itemBuilder: (_, __) => const LoadingShimmer(height: double.infinity),
      );
    }
    if (state.matches.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text('🍽',
                  style: TextStyle(fontSize: 36)),
              SizedBox(height: 8),
              Text(
                'No matches yet',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Tell Savor-AI what you\'re craving and matches will land here.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12, color: AppColors.text3, height: 1.4),
              ),
            ],
          ),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.62,
      ),
      itemCount: state.matches.length,
      itemBuilder: (_, i) {
        final d = state.matches[i];
        return VectorDishCard(
          dish: d,
          compareMode: state.compareMode,
          selected: state.selectedIds.contains(d.id),
          onCompareTap: () {
            final bloc = context.read<SavorAiSearchBloc>();
            if (state.compareMode) {
              bloc.add(SavorAiSearchCompareSelected(d.id));
            } else {
              bloc
                ..add(const SavorAiSearchCompareToggled())
                ..add(SavorAiSearchCompareSelected(d.id));
            }
          },
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state});
  final SavorAiSearchState state;

  @override
  Widget build(BuildContext context) {
    return SavorarHeader(
      verticalPadding: 10,
      child: Row(
        children: [
          const BackArrow(),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${state.matches.length} matches',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const Text(
                  'Vector search · Savor-AI',
                  style: TextStyle(fontSize: 11, color: AppColors.text3),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => context
                .read<SavorAiSearchBloc>()
                .add(const SavorAiSearchCompareToggled()),
            child: Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: state.compareMode
                    ? AppColors.primary
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.compare_arrows,
                    size: 13,
                    color: state.compareMode ? Colors.white : AppColors.text,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    state.compareMode
                        ? 'Compare · ${state.selectedIds.length}/2'
                        : 'Compare',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: state.compareMode ? Colors.white : AppColors.text,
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

class _Summary extends StatelessWidget {
  const _Summary({required this.state});
  final SavorAiSearchState state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AIBadge(size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                state.compareMode
                    ? 'Pick up to 2 dishes to compare side-by-side.'
                    : 'Top 3 lean Thai/Indian. Tap Compare above to compare 2 dishes.',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.text2, height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.filters,
    required this.active,
    required this.onSelect,
  });
  final List<String> filters;
  final String active;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final f = filters[i];
          return AuChip(
            label: f,
            selected: f == active,
            onTap: () => onSelect(f),
          );
        },
      ),
    );
  }
}

class _CompareCta extends StatelessWidget {
  const _CompareCta({required this.state});
  final SavorAiSearchState state;

  @override
  Widget build(BuildContext context) {
    final ready = state.selectedIds.length == 2;
    return GestureDetector(
      onTap: ready ? () => context.push(AppRoutes.savorAiCompare) : null,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: ready ? AppColors.primary : AppColors.text,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: Colors.black54, blurRadius: 32, offset: Offset(0, 12)),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${state.selectedIds.length}/2 selected',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: ready ? Colors.white : AppColors.bg,
                    ),
                  ),
                  Text(
                    ready
                        ? 'Tap to compare'
                        : 'Pick ${2 - state.selectedIds.length} more',
                    style: TextStyle(
                      fontSize: 10,
                      color: (ready ? Colors.white : AppColors.bg)
                          .withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              'Compare →',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: ready ? Colors.white : AppColors.bg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
