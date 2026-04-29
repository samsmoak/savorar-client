import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/dish_match.dart';
import '../../data/repositories/savor_ai_repository.dart';

abstract class SavorAiSearchEvent extends Equatable {
  const SavorAiSearchEvent();
  @override
  List<Object?> get props => const [];
}

class SavorAiSearchRequested extends SavorAiSearchEvent {
  const SavorAiSearchRequested({this.query = '', this.filter});
  final String query;
  final String? filter;
  @override
  List<Object?> get props => [query, filter];
}

class SavorAiSearchCompareToggled extends SavorAiSearchEvent {
  const SavorAiSearchCompareToggled();
}

class SavorAiSearchCompareSelected extends SavorAiSearchEvent {
  const SavorAiSearchCompareSelected(this.dishId);
  final String dishId;
  @override
  List<Object?> get props => [dishId];
}

class SavorAiSearchFilterSelected extends SavorAiSearchEvent {
  const SavorAiSearchFilterSelected(this.filter);
  final String filter;
  @override
  List<Object?> get props => [filter];
}

class SavorAiSearchState extends Equatable {
  const SavorAiSearchState({
    this.matches = const [],
    this.busy = false,
    this.compareMode = false,
    this.selectedIds = const [],
    this.activeFilter = 'All',
  });

  final List<DishMatch> matches;
  final bool busy;
  final bool compareMode;
  final List<String> selectedIds;
  final String activeFilter;

  SavorAiSearchState copyWith({
    List<DishMatch>? matches,
    bool? busy,
    bool? compareMode,
    List<String>? selectedIds,
    String? activeFilter,
  }) =>
      SavorAiSearchState(
        matches: matches ?? this.matches,
        busy: busy ?? this.busy,
        compareMode: compareMode ?? this.compareMode,
        selectedIds: selectedIds ?? this.selectedIds,
        activeFilter: activeFilter ?? this.activeFilter,
      );

  @override
  List<Object?> get props =>
      [matches.length, busy, compareMode, selectedIds, activeFilter];
}

class SavorAiSearchBloc extends Bloc<SavorAiSearchEvent, SavorAiSearchState> {
  SavorAiSearchBloc(this._repo) : super(const SavorAiSearchState()) {
    on<SavorAiSearchRequested>(_search);
    on<SavorAiSearchCompareToggled>(_toggleCompare);
    on<SavorAiSearchCompareSelected>(_select);
    on<SavorAiSearchFilterSelected>(
      (e, emit) => emit(state.copyWith(activeFilter: e.filter)),
    );
  }

  final SavorAiRepository _repo;

  Future<void> _search(
    SavorAiSearchRequested event,
    Emitter<SavorAiSearchState> emit,
  ) async {
    emit(state.copyWith(busy: true));
    final matches = await _repo.search(query: event.query);
    emit(state.copyWith(busy: false, matches: matches));
  }

  void _toggleCompare(
      SavorAiSearchCompareToggled event, Emitter<SavorAiSearchState> emit) {
    emit(state.copyWith(
      compareMode: !state.compareMode,
      selectedIds: const [],
    ));
  }

  void _select(
    SavorAiSearchCompareSelected event,
    Emitter<SavorAiSearchState> emit,
  ) {
    final ids = [...state.selectedIds];
    if (ids.contains(event.dishId)) {
      ids.remove(event.dishId);
    } else if (ids.length < 2) {
      ids.add(event.dishId);
    }
    emit(state.copyWith(selectedIds: ids));
  }
}
