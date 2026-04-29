import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_shimmer.dart';
import '../../data/models/review.dart';
import '../bloc/reviews_bloc.dart';
import '../widgets/star_rating.dart';

class RestaurantReviewsPage extends StatefulWidget {
  const RestaurantReviewsPage({super.key, required this.restaurantId});
  final String restaurantId;

  @override
  State<RestaurantReviewsPage> createState() => _RestaurantReviewsPageState();
}

class _RestaurantReviewsPageState extends State<RestaurantReviewsPage> {
  @override
  void initState() {
    super.initState();
    context
        .read<ReviewsBloc>()
        .add(ReviewsLoadRequested(widget.restaurantId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reviews')),
      body: BlocBuilder<ReviewsBloc, ReviewsState>(
        builder: (context, state) {
          if (state.status == ReviewsStatus.loading &&
              state.reviews.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.xl2),
              child: Column(
                children: [
                  LoadingShimmer(height: 100),
                  SizedBox(height: AppSpacing.md),
                  LoadingShimmer(height: 100),
                ],
              ),
            );
          }
          if (state.status == ReviewsStatus.error &&
              state.reviews.isEmpty) {
            return ErrorState(
              message: state.errorMessage,
              onRetry: () => context.read<ReviewsBloc>().add(
                    ReviewsLoadRequested(widget.restaurantId),
                  ),
            );
          }
          if (state.reviews.isEmpty) {
            return const EmptyState(
              title: 'No reviews yet',
              icon: Icons.rate_review_outlined,
              message: 'Be the first to share your experience.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.xl2),
            itemCount: state.reviews.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: AppSpacing.md),
            itemBuilder: (_, i) => _ReviewTile(review: state.reviews[i]),
          );
        },
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});
  final Review review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StarRating(value: review.rating, size: 18),
              const Spacer(),
              Text(
                DateFormat.yMMMd().format(review.createdAt.toLocal()),
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: AppColors.textHint),
              ),
            ],
          ),
          if (review.comment.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(review.comment, style: theme.textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}
