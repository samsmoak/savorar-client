import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../data/models/review.dart';
import '../../data/repositories/reviews_repository.dart';

abstract class ReviewsEvent extends Equatable {
  const ReviewsEvent();
  @override
  List<Object?> get props => const [];
}

class ReviewsLoadRequested extends ReviewsEvent {
  const ReviewsLoadRequested(this.restaurantId);
  final String restaurantId;
  @override
  List<Object?> get props => [restaurantId];
}

class ReviewSubmitted extends ReviewsEvent {
  const ReviewSubmitted({
    required this.orderId,
    required this.rating,
    this.comment = '',
  });
  final String orderId;
  final int rating;
  final String comment;

  @override
  List<Object?> get props => [orderId, rating, comment];
}

enum ReviewsStatus { idle, loading, ready, submitting, submitted, error }

class ReviewsState extends Equatable {
  const ReviewsState({
    this.status = ReviewsStatus.idle,
    this.reviews = const [],
    this.errorMessage,
  });

  final ReviewsStatus status;
  final List<Review> reviews;
  final String? errorMessage;

  ReviewsState copyWith({
    ReviewsStatus? status,
    List<Review>? reviews,
    String? errorMessage,
    bool clearError = false,
  }) =>
      ReviewsState(
        status: status ?? this.status,
        reviews: reviews ?? this.reviews,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props => [status, reviews, errorMessage];
}

class ReviewsBloc extends Bloc<ReviewsEvent, ReviewsState> {
  ReviewsBloc(this._repository) : super(const ReviewsState()) {
    on<ReviewsLoadRequested>(_load);
    on<ReviewSubmitted>(_submit);
  }

  final ReviewsRepository _repository;

  Future<void> _load(
    ReviewsLoadRequested event,
    Emitter<ReviewsState> emit,
  ) async {
    emit(state.copyWith(status: ReviewsStatus.loading, clearError: true));
    try {
      final reviews =
          await _repository.listForRestaurant(event.restaurantId);
      emit(state.copyWith(status: ReviewsStatus.ready, reviews: reviews));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: ReviewsStatus.error,
        errorMessage: e.message,
      ));
    }
  }

  Future<void> _submit(
    ReviewSubmitted event,
    Emitter<ReviewsState> emit,
  ) async {
    emit(state.copyWith(status: ReviewsStatus.submitting, clearError: true));
    try {
      await _repository.create(
        orderId: event.orderId,
        rating: event.rating,
        comment: event.comment,
      );
      emit(state.copyWith(status: ReviewsStatus.submitted));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: ReviewsStatus.error,
        errorMessage: e.message,
      ));
    }
  }
}
