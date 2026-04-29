import '../../../restaurant/presentation/bloc/cart_bloc.dart';
import '../sources/checkout_remote_data_source.dart';

class CheckoutRepository {
  CheckoutRepository(this._remote);
  final CheckoutRemoteDataSource _remote;

  Future<CheckoutIntentResult> createIntent({
    required String restaurantId,
    required String orderType,
    required String customerName,
    required String customerPhone,
    String customerEmail = '',
    String deliveryAddress = '',
    String deliveryCity = '',
    String deliveryState = '',
    String deliveryZip = '',
    String deliveryNotes = '',
    String specialInstructions = '',
    required List<CartLine> lines,
    bool savePaymentMethod = false,
    String? paymentMethodId,
  }) =>
      _remote.createIntent(
        restaurantId: restaurantId,
        orderType: orderType,
        customerName: customerName,
        customerPhone: customerPhone,
        customerEmail: customerEmail,
        deliveryAddress: deliveryAddress,
        deliveryCity: deliveryCity,
        deliveryState: deliveryState,
        deliveryZip: deliveryZip,
        deliveryNotes: deliveryNotes,
        specialInstructions: specialInstructions,
        lines: lines,
        savePaymentMethod: savePaymentMethod,
        paymentMethodId: paymentMethodId,
      );
}
