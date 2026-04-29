import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../restaurant/data/models/restaurant.dart';
import '../../data/repositories/discovery_repository.dart';

abstract class DiscoveryEvent extends Equatable {
  const DiscoveryEvent();
  @override
  List<Object?> get props => const [];
}

class DiscoveryHomeRequested extends DiscoveryEvent {
  const DiscoveryHomeRequested({this.cuisine, this.lat, this.lng});
  final String? cuisine;
  final double? lat;
  final double? lng;

  @override
  List<Object?> get props => [cuisine, lat, lng];
}

class DiscoverySearchRequested extends DiscoveryEvent {
  const DiscoverySearchRequested({
    required this.query,
    this.lat,
    this.lng,
  });
  final String query;
  final double? lat;
  final double? lng;

  @override
  List<Object?> get props => [query, lat, lng];
}

enum DiscoveryStatus { idle, loading, ready, error }

class DiscoveryState extends Equatable {
  const DiscoveryState({
    this.status = DiscoveryStatus.idle,
    this.restaurants = const [],
    this.errorMessage,
    this.activeQuery = '',
  });

  final DiscoveryStatus status;
  final List<Restaurant> restaurants;
  final String? errorMessage;
  final String activeQuery;

  DiscoveryState copyWith({
    DiscoveryStatus? status,
    List<Restaurant>? restaurants,
    String? errorMessage,
    String? activeQuery,
    bool clearError = false,
  }) =>
      DiscoveryState(
        status: status ?? this.status,
        restaurants: restaurants ?? this.restaurants,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        activeQuery: activeQuery ?? this.activeQuery,
      );

  @override
  List<Object?> get props => [status, restaurants, errorMessage, activeQuery];
}

class DiscoveryBloc extends Bloc<DiscoveryEvent, DiscoveryState> {
  DiscoveryBloc(this._repository) : super(const DiscoveryState()) {
    on<DiscoveryHomeRequested>(_home);
    on<DiscoverySearchRequested>(_search);
  }

  final DiscoveryRepository _repository;

  Future<void> _home(
    DiscoveryHomeRequested event,
    Emitter<DiscoveryState> emit,
  ) async {
    emit(state.copyWith(
      status: DiscoveryStatus.loading,
      clearError: true,
      activeQuery: '',
    ));
    try {
      final result = await _repository.list(
        cuisine: event.cuisine,
        lat: event.lat,
        lng: event.lng,
      );
      emit(state.copyWith(
        status: DiscoveryStatus.ready,
        restaurants: result.restaurants,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: DiscoveryStatus.error,
        errorMessage: e.message,
      ));
    }
  }

  Future<void> _search(
    DiscoverySearchRequested event,
    Emitter<DiscoveryState> emit,
  ) async {
    emit(state.copyWith(
      status: DiscoveryStatus.loading,
      clearError: true,
      activeQuery: event.query,
    ));
    try {
      final result = await _repository.search(
        query: event.query,
        lat: event.lat,
        lng: event.lng,
      );
      emit(state.copyWith(
        status: DiscoveryStatus.ready,
        restaurants: result.restaurants,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: DiscoveryStatus.error,
        errorMessage: e.message,
      ));
    }
  }
}
