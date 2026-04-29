import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../../../discovery/presentation/widgets/restaurant_card.dart';
import '../bloc/favorites_bloc.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  void initState() {
    super.initState();
    context.read<FavoritesBloc>().add(const FavoritesLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: BlocBuilder<FavoritesBloc, FavoritesState>(
        builder: (context, state) {
          if (state.status == FavoritesStatus.loading &&
              state.favorites.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.xl2),
              child: Column(
                children: [
                  LoadingShimmer(height: 200),
                  SizedBox(height: AppSpacing.lg),
                  LoadingShimmer(height: 200),
                ],
              ),
            );
          }
          if (state.status == FavoritesStatus.error &&
              state.favorites.isEmpty) {
            return ErrorState(
              message: state.errorMessage,
              onRetry: () => context
                  .read<FavoritesBloc>()
                  .add(const FavoritesLoadRequested()),
            );
          }
          if (state.favorites.isEmpty) {
            return EmptyState(
              title: 'No favourites yet',
              icon: Icons.favorite_border,
              message: 'Tap the heart on a restaurant to save it here.',
              actionLabel: 'Discover restaurants',
              onAction: () => context.go(AppRoutes.home),
            );
          }
          return RefreshIndicator(
            color: AppColors.redVibrant,
            onRefresh: () async {
              context
                  .read<FavoritesBloc>()
                  .add(const FavoritesLoadRequested());
              await context
                  .read<FavoritesBloc>()
                  .stream
                  .firstWhere((s) => s.status != FavoritesStatus.loading);
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.xl2),
              itemCount: state.favorites.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.lg),
              itemBuilder: (_, i) => RestaurantCard(
                restaurant: state.favorites[i],
                onTap: () => context.push(
                  AppRoutes.restaurant(state.favorites[i].id),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
