import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/taste_profile.dart';
import '../../data/repositories/savor_ai_repository.dart';

abstract class TasteProfileEvent extends Equatable {
  const TasteProfileEvent();
  @override
  List<Object?> get props => const [];
}

class TasteProfileLoadRequested extends TasteProfileEvent {
  const TasteProfileLoadRequested();
}

class TasteProfileChanged extends TasteProfileEvent {
  const TasteProfileChanged(this.profile);
  final TasteProfile profile;
  @override
  List<Object?> get props => [profile];
}

class TasteProfileSaveRequested extends TasteProfileEvent {
  const TasteProfileSaveRequested();
}

class TasteProfileState extends Equatable {
  const TasteProfileState({
    required this.profile,
    this.busy = false,
    this.saved = false,
  });

  final TasteProfile profile;
  final bool busy;
  final bool saved;

  TasteProfileState copyWith({
    TasteProfile? profile,
    bool? busy,
    bool? saved,
  }) =>
      TasteProfileState(
        profile: profile ?? this.profile,
        busy: busy ?? this.busy,
        saved: saved ?? this.saved,
      );

  @override
  List<Object?> get props => [profile, busy, saved];
}

class TasteProfileBloc extends Bloc<TasteProfileEvent, TasteProfileState> {
  TasteProfileBloc(this._repo)
      : super(const TasteProfileState(profile: TasteProfile())) {
    on<TasteProfileLoadRequested>((_, emit) async {
      final p = await _repo.getTasteProfile();
      emit(state.copyWith(profile: p));
    });
    on<TasteProfileChanged>(
      (e, emit) => emit(state.copyWith(profile: e.profile, saved: false)),
    );
    on<TasteProfileSaveRequested>((_, emit) async {
      emit(state.copyWith(busy: true));
      final p = await _repo.putTasteProfile(state.profile);
      emit(state.copyWith(busy: false, profile: p, saved: true));
    });
  }

  final SavorAiRepository _repo;
}
