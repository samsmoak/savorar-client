import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../data/models/order.dart';
import '../../data/repositories/orders_repository.dart';

abstract class OrdersListEvent extends Equatable {
  const OrdersListEvent();
  @override
  List<Object?> get props => const [];
}

class OrdersListLoadRequested extends OrdersListEvent {
  const OrdersListLoadRequested();
}

enum OrdersListStatus { idle, loading, ready, error }

class OrdersListState extends Equatable {
  const OrdersListState({
    this.status = OrdersListStatus.idle,
    this.orders = const [],
    this.errorMessage,
  });

  final OrdersListStatus status;
  final List<Order> orders;
  final String? errorMessage;

  List<Order> get active => orders
      .where((o) =>
          o.status != OrderStatus.completed &&
          o.status != OrderStatus.delivered &&
          o.status != OrderStatus.cancelled)
      .toList(growable: false);

  List<Order> get history => orders
      .where((o) =>
          o.status == OrderStatus.completed ||
          o.status == OrderStatus.delivered ||
          o.status == OrderStatus.cancelled)
      .toList(growable: false);

  OrdersListState copyWith({
    OrdersListStatus? status,
    List<Order>? orders,
    String? errorMessage,
    bool clearError = false,
  }) =>
      OrdersListState(
        status: status ?? this.status,
        orders: orders ?? this.orders,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props => [status, orders, errorMessage];
}

class OrdersListBloc extends Bloc<OrdersListEvent, OrdersListState> {
  OrdersListBloc(this._repository) : super(const OrdersListState()) {
    on<OrdersListLoadRequested>(_load);
  }

  final OrdersRepository _repository;

  Future<void> _load(
    OrdersListLoadRequested event,
    Emitter<OrdersListState> emit,
  ) async {
    emit(state.copyWith(status: OrdersListStatus.loading, clearError: true));
    try {
      final orders = await _repository.mine();
      emit(state.copyWith(status: OrdersListStatus.ready, orders: orders));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: OrdersListStatus.error,
        errorMessage: e.message,
      ));
    }
  }
}
