import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../data/models/payment_method.dart';
import '../../data/repositories/payment_methods_repository.dart';

abstract class PaymentMethodsEvent extends Equatable {
  const PaymentMethodsEvent();
  @override
  List<Object?> get props => const [];
}

class PaymentMethodsLoadRequested extends PaymentMethodsEvent {
  const PaymentMethodsLoadRequested();
}

class PaymentMethodsDetachRequested extends PaymentMethodsEvent {
  const PaymentMethodsDetachRequested(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

enum PaymentMethodsStatus { idle, loading, ready, error }

class PaymentMethodsState extends Equatable {
  const PaymentMethodsState({
    this.status = PaymentMethodsStatus.idle,
    this.methods = const [],
    this.errorMessage,
  });

  final PaymentMethodsStatus status;
  final List<PaymentMethodInfo> methods;
  final String? errorMessage;

  PaymentMethodsState copyWith({
    PaymentMethodsStatus? status,
    List<PaymentMethodInfo>? methods,
    String? errorMessage,
    bool clearError = false,
  }) =>
      PaymentMethodsState(
        status: status ?? this.status,
        methods: methods ?? this.methods,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props => [status, methods, errorMessage];
}

class PaymentMethodsBloc
    extends Bloc<PaymentMethodsEvent, PaymentMethodsState> {
  PaymentMethodsBloc(this._repository) : super(const PaymentMethodsState()) {
    on<PaymentMethodsLoadRequested>(_load);
    on<PaymentMethodsDetachRequested>(_detach);
  }

  final PaymentMethodsRepository _repository;

  Future<void> _load(
    PaymentMethodsLoadRequested event,
    Emitter<PaymentMethodsState> emit,
  ) async {
    emit(state.copyWith(
        status: PaymentMethodsStatus.loading, clearError: true));
    try {
      final methods = await _repository.list();
      emit(state.copyWith(
        status: PaymentMethodsStatus.ready,
        methods: methods,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: PaymentMethodsStatus.error,
        errorMessage: e.message,
      ));
    }
  }

  Future<void> _detach(
    PaymentMethodsDetachRequested event,
    Emitter<PaymentMethodsState> emit,
  ) async {
    try {
      await _repository.detach(event.id);
      emit(state.copyWith(
        methods: state.methods.where((m) => m.id != event.id).toList(),
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: PaymentMethodsStatus.error,
        errorMessage: e.message,
      ));
    }
  }
}
