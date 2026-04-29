import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../auth/data/models/customer_profile.dart';
import '../../../restaurant/presentation/bloc/cart_bloc.dart';
import '../../data/repositories/checkout_repository.dart';
import '../../data/sources/checkout_remote_data_source.dart';

abstract class CheckoutEvent extends Equatable {
  const CheckoutEvent();
  @override
  List<Object?> get props => const [];
}

class CheckoutOrderTypeChanged extends CheckoutEvent {
  const CheckoutOrderTypeChanged(this.orderType);
  final String orderType; // 'pickup' | 'delivery'
  @override
  List<Object?> get props => [orderType];
}

class CheckoutAddressSelected extends CheckoutEvent {
  const CheckoutAddressSelected(this.address);
  final SavedAddress? address;
  @override
  List<Object?> get props => [address?.id];
}

class CheckoutSubmitted extends CheckoutEvent {
  const CheckoutSubmitted({
    required this.restaurantId,
    required this.lines,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    this.savePaymentMethod = false,
    this.paymentMethodId,
  });

  final String restaurantId;
  final List<CartLine> lines;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final bool savePaymentMethod;
  final String? paymentMethodId;

  @override
  List<Object?> get props => [
        restaurantId,
        lines,
        customerName,
        customerPhone,
        customerEmail,
        savePaymentMethod,
        paymentMethodId,
      ];
}

enum CheckoutStatus { idle, submitting, success, error }

class CheckoutState extends Equatable {
  const CheckoutState({
    this.orderType = 'pickup',
    this.selectedAddress,
    this.status = CheckoutStatus.idle,
    this.intent,
    this.errorMessage,
  });

  final String orderType;
  final SavedAddress? selectedAddress;
  final CheckoutStatus status;
  final CheckoutIntentResult? intent;
  final String? errorMessage;

  CheckoutState copyWith({
    String? orderType,
    SavedAddress? selectedAddress,
    bool clearAddress = false,
    CheckoutStatus? status,
    CheckoutIntentResult? intent,
    String? errorMessage,
    bool clearError = false,
  }) =>
      CheckoutState(
        orderType: orderType ?? this.orderType,
        selectedAddress:
            clearAddress ? null : (selectedAddress ?? this.selectedAddress),
        status: status ?? this.status,
        intent: intent ?? this.intent,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props =>
      [orderType, selectedAddress?.id, status, intent?.orderNumber, errorMessage];
}

class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutBloc(this._repository) : super(const CheckoutState()) {
    on<CheckoutOrderTypeChanged>(
        (e, emit) => emit(state.copyWith(orderType: e.orderType)));
    on<CheckoutAddressSelected>((e, emit) => emit(state.copyWith(
          selectedAddress: e.address,
          clearAddress: e.address == null,
        )));
    on<CheckoutSubmitted>(_submit);
  }

  final CheckoutRepository _repository;

  Future<void> _submit(
    CheckoutSubmitted event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(state.copyWith(status: CheckoutStatus.submitting, clearError: true));
    try {
      final intent = await _repository.createIntent(
        restaurantId: event.restaurantId,
        orderType: state.orderType,
        customerName: event.customerName,
        customerPhone: event.customerPhone,
        customerEmail: event.customerEmail,
        deliveryAddress: state.selectedAddress?.address ?? '',
        deliveryCity: state.selectedAddress?.city ?? '',
        deliveryState: state.selectedAddress?.state ?? '',
        deliveryZip: state.selectedAddress?.zip ?? '',
        lines: event.lines,
        savePaymentMethod: event.savePaymentMethod,
        paymentMethodId: event.paymentMethodId,
      );
      emit(state.copyWith(
        status: CheckoutStatus.success,
        intent: intent,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: CheckoutStatus.error,
        errorMessage: e.message,
      ));
    }
  }
}
