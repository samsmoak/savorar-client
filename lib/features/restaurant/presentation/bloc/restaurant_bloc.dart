import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../data/models/menu_item.dart';
import '../../data/models/restaurant.dart';
import '../../data/repositories/restaurant_repository.dart';

abstract class RestaurantEvent extends Equatable {
  const RestaurantEvent();
  @override
  List<Object?> get props => const [];
}

class RestaurantLoadRequested extends RestaurantEvent {
  const RestaurantLoadRequested(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

enum RestaurantStatus { idle, loading, ready, error }

class RestaurantState extends Equatable {
  const RestaurantState({
    this.status = RestaurantStatus.idle,
    this.restaurant,
    this.categories = const [],
    this.isOpen = true,
    this.errorMessage,
  });

  final RestaurantStatus status;
  final Restaurant? restaurant;
  final List<MenuCategory> categories;
  final bool isOpen;
  final String? errorMessage;

  RestaurantState copyWith({
    RestaurantStatus? status,
    Restaurant? restaurant,
    List<MenuCategory>? categories,
    bool? isOpen,
    String? errorMessage,
    bool clearError = false,
  }) =>
      RestaurantState(
        status: status ?? this.status,
        restaurant: restaurant ?? this.restaurant,
        categories: categories ?? this.categories,
        isOpen: isOpen ?? this.isOpen,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props =>
      [status, restaurant?.id, categories, isOpen, errorMessage];
}

class RestaurantBloc extends Bloc<RestaurantEvent, RestaurantState> {
  RestaurantBloc(this._repository) : super(const RestaurantState()) {
    on<RestaurantLoadRequested>(_load);
  }

  final RestaurantRepository _repository;

  Future<void> _load(
    RestaurantLoadRequested event,
    Emitter<RestaurantState> emit,
  ) async {
    emit(state.copyWith(status: RestaurantStatus.loading, clearError: true));
    try {
      final restaurant = await _repository.get(event.id);
      final categories = await _repository.menu(event.id);
      bool isOpen = true;
      try {
        isOpen = await _repository.isOpen(event.id);
      } on ApiException {
        // Status endpoint optional — fall back to "open".
      }
      emit(state.copyWith(
        status: RestaurantStatus.ready,
        restaurant: restaurant,
        categories: categories,
        isOpen: isOpen,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: RestaurantStatus.error,
        errorMessage: e.message,
      ));
    }
  }
}
