import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/craving.dart';
import '../../data/repositories/savor_ai_repository.dart';

abstract class CravingsEvent extends Equatable {
  const CravingsEvent();
  @override
  List<Object?> get props => const [];
}

class CravingsLoadRequested extends CravingsEvent {
  const CravingsLoadRequested();
}

class CravingsPinToggled extends CravingsEvent {
  const CravingsPinToggled(this.id, this.pinned);
  final String id;
  final bool pinned;
  @override
  List<Object?> get props => [id, pinned];
}

class CravingsState extends Equatable {
  const CravingsState({this.items = const [], this.busy = false});
  final List<Craving> items;
  final bool busy;

  @override
  List<Object?> get props => [items.length, busy];
}

class CravingsBloc extends Bloc<CravingsEvent, CravingsState> {
  CravingsBloc(this._repo) : super(const CravingsState()) {
    on<CravingsLoadRequested>((_, emit) async {
      emit(const CravingsState(busy: true));
      final items = await _repo.cravings();
      emit(CravingsState(items: items));
    });
    on<CravingsPinToggled>((e, emit) async {
      await _repo.pinCraving(e.id, pinned: e.pinned);
      final items = await _repo.cravings();
      emit(CravingsState(items: items));
    });
  }

  final SavorAiRepository _repo;
}
