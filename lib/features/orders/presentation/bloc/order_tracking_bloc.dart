import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/network/websocket_client.dart';
import '../../data/models/order.dart';
import '../../data/repositories/orders_repository.dart';

abstract class OrderTrackingEvent extends Equatable {
  const OrderTrackingEvent();
  @override
  List<Object?> get props => const [];
}

class OrderTrackingStarted extends OrderTrackingEvent {
  const OrderTrackingStarted({
    required this.restaurantId,
    required this.orderNumber,
  });
  final String restaurantId;
  final String orderNumber;

  @override
  List<Object?> get props => [restaurantId, orderNumber];
}

class _OrderUpdateReceived extends OrderTrackingEvent {
  const _OrderUpdateReceived(this.order);
  final Order order;
  @override
  List<Object?> get props => [order.orderNumber, order.status];
}

class _ConnectionStateChanged extends OrderTrackingEvent {
  const _ConnectionStateChanged({required this.connected});
  final bool connected;
  @override
  List<Object?> get props => [connected];
}

enum OrderTrackingStatus { idle, loading, ready, error }

class OrderTrackingState extends Equatable {
  const OrderTrackingState({
    this.status = OrderTrackingStatus.idle,
    this.order,
    this.connected = false,
    this.errorMessage,
  });

  final OrderTrackingStatus status;
  final Order? order;
  final bool connected;
  final String? errorMessage;

  OrderTrackingState copyWith({
    OrderTrackingStatus? status,
    Order? order,
    bool? connected,
    String? errorMessage,
    bool clearError = false,
  }) =>
      OrderTrackingState(
        status: status ?? this.status,
        order: order ?? this.order,
        connected: connected ?? this.connected,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props =>
      [status, order?.orderNumber, order?.status, connected, errorMessage];
}

class OrderTrackingBloc
    extends Bloc<OrderTrackingEvent, OrderTrackingState> {
  OrderTrackingBloc({
    required OrdersRepository repository,
    required WebSocketClient ws,
  })  : _repository = repository,
        _ws = ws,
        super(const OrderTrackingState()) {
    on<OrderTrackingStarted>(_start);
    on<_OrderUpdateReceived>((event, emit) {
      emit(state.copyWith(
        status: OrderTrackingStatus.ready,
        order: event.order,
      ));
    });
    on<_ConnectionStateChanged>((event, emit) {
      emit(state.copyWith(connected: event.connected));
    });
  }

  final OrdersRepository _repository;
  final WebSocketClient _ws;
  StreamSubscription<Map<String, dynamic>>? _wsSubscription;

  Future<void> _start(
    OrderTrackingStarted event,
    Emitter<OrderTrackingState> emit,
  ) async {
    emit(state.copyWith(
        status: OrderTrackingStatus.loading, clearError: true));
    try {
      final order = await _repository.track(
        restaurantId: event.restaurantId,
        orderNumber: event.orderNumber,
      );
      emit(state.copyWith(
        status: OrderTrackingStatus.ready,
        order: order,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: OrderTrackingStatus.error,
        errorMessage: e.message,
      ));
    }

    await _wsSubscription?.cancel();
    _wsSubscription = _ws
        .connect(ApiEndpoints.wsOrderTracking(event.orderNumber))
        .listen(
      (envelope) {
        add(const _ConnectionStateChanged(connected: true));
        final orderJson = envelope['order'];
        if (orderJson is Map<String, dynamic>) {
          add(_OrderUpdateReceived(Order.fromJson(orderJson)));
        }
      },
      onError: (_) =>
          add(const _ConnectionStateChanged(connected: false)),
      onDone: () =>
          add(const _ConnectionStateChanged(connected: false)),
    );
  }

  @override
  Future<void> close() async {
    await _wsSubscription?.cancel();
    return super.close();
  }
}
