import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../restaurant/presentation/bloc/cart_bloc.dart';

class CheckoutIntentResult {
  const CheckoutIntentResult({
    required this.clientSecret,
    required this.orderId,
    required this.orderNumber,
    required this.total,
    required this.currency,
  });

  final String clientSecret;
  final String orderId;
  final String orderNumber;
  final double total;
  final String currency;

  factory CheckoutIntentResult.fromJson(Map<String, dynamic> json) =>
      CheckoutIntentResult(
        clientSecret: json['client_secret'] as String? ??
            json['clientSecret'] as String? ??
            '',
        orderId: json['order_id'] as String? ??
            json['orderId'] as String? ??
            '',
        orderNumber: json['order_number'] as String? ??
            json['orderNumber'] as String? ??
            '',
        total: (json['total'] as num?)?.toDouble() ?? 0,
        currency: json['currency'] as String? ?? 'usd',
      );
}

class CheckoutRemoteDataSource {
  CheckoutRemoteDataSource(this._client);
  final ApiClient _client;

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
  }) async {
    final body = <String, dynamic>{
      'order_type': orderType,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'customer_email': customerEmail,
      'delivery_address': deliveryAddress,
      'delivery_city': deliveryCity,
      'delivery_state': deliveryState,
      'delivery_zip': deliveryZip,
      'delivery_notes': deliveryNotes,
      'special_instructions': specialInstructions,
      'items': lines
          .map((l) => {
                'menu_item_id': l.menuItemId,
                'quantity': l.quantity,
                if (l.sizeName != null && l.sizeName!.isNotEmpty)
                  'selected_size': {'name': l.sizeName},
                'selected_extras': l.extraNames
                    .map((n) => {'name': n})
                    .toList(growable: false),
                'special_instructions': l.specialInstructions,
              })
          .toList(growable: false),
      'save_payment_method': savePaymentMethod,
      if (paymentMethodId != null) 'payment_method_id': paymentMethodId,
    };
    final res = await _client.post<Map<String, dynamic>>(
      ApiEndpoints.checkoutCreateIntent(restaurantId),
      data: body,
    );
    return CheckoutIntentResult.fromJson(res.data ?? const {});
  }
}
