import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../restaurant/data/models/restaurant.dart';
import '../../data/repositories/favorites_repository.dart';

abstract class FavoritesEvent extends Equatable {
  const FavoritesEvent();
  @override
  List<Object?> get props => const [];
}

class FavoritesLoadRequested extends FavoritesEvent {
  const FavoritesLoadRequested();
}

class FavoritesToggleRequested extends FavoritesEvent {
  const FavoritesToggleRequested(this.restaurantId);
  final String restaurantId;
  @override
  List<Object?> get props => [restaurantId];
}

enum FavoritesStatus { idle, loading, ready, error }

class FavoritesState extends Equatable {
  const FavoritesState({
    this.status = FavoritesStatus.idle,
    this.favorites = const [],
    this.errorMessage,
  });

  final FavoritesStatus status;
  final List<Restaurant> favorites;
  final String? errorMessage;

  Set<String> get ids =>
      favorites.map((r) => r.id).toSet();

  bool isFavorited(String id) => ids.contains(id);

  FavoritesState copyWith({
    FavoritesStatus? status,
    List<Restaurant>? favorites,
    String? errorMessage,
    bool clearError = false,
  }) =>
      FavoritesState(
        status: status ?? this.status,
        favorites: favorites ?? this.favorites,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props => [status, favorites, errorMessage];
}

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  FavoritesBloc(this._repository) : super(const FavoritesState()) {
    on<FavoritesLoadRequested>(_load);
    on<FavoritesToggleRequested>(_toggle);
  }

  final FavoritesRepository _repository;

  Future<void> _load(
    FavoritesLoadRequested event,
    Emitter<FavoritesState> emit,
  ) async {
    emit(state.copyWith(status: FavoritesStatus.loading, clearError: true));
    try {
      final list = await _repository.list();
      emit(state.copyWith(status: FavoritesStatus.ready, favorites: list));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: FavoritesStatus.error,
        errorMessage: e.message,
      ));
    }
  }

  Future<void> _toggle(
    FavoritesToggleRequested event,
    Emitter<FavoritesState> emit,
  ) async {
    final wasFavorited = state.isFavorited(event.restaurantId);
    try {
      if (wasFavorited) {
        await _repository.remove(event.restaurantId);
        emit(state.copyWith(
          favorites: state.favorites
              .where((r) => r.id != event.restaurantId)
              .toList(growable: false),
        ));
      } else {
        await _repository.add(event.restaurantId);
        // Trigger a reload to fetch the full Restaurant payload.
        add(const FavoritesLoadRequested());
      }
    } on ApiException catch (e) {
      emit(state.copyWith(errorMessage: e.message));
    }
  }
}
