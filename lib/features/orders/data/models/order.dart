class OrderLineSize {
  const OrderLineSize({required this.name, required this.priceModifier});
  final String name;
  final double priceModifier;

  factory OrderLineSize.fromJson(Map<String, dynamic> json) => OrderLineSize(
        name: json['name'] as String? ?? '',
        priceModifier:
            (json['price_modifier'] as num?)?.toDouble() ?? 0,
      );
}

class OrderLineExtra {
  const OrderLineExtra({required this.name, required this.price});
  final String name;
  final double price;

  factory OrderLineExtra.fromJson(Map<String, dynamic> json) => OrderLineExtra(
        name: json['name'] as String? ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0,
      );
}

class OrderLine {
  const OrderLine({
    required this.id,
    required this.name,
    required this.quantity,
    required this.basePrice,
    this.selectedSize,
    this.selectedExtras = const [],
    this.specialInstructions = '',
    required this.itemTotal,
  });

  final String id;
  final String name;
  final int quantity;
  final double basePrice;
  final OrderLineSize? selectedSize;
  final List<OrderLineExtra> selectedExtras;
  final String specialInstructions;
  final double itemTotal;

  factory OrderLine.fromJson(Map<String, dynamic> json) {
    final size = json['selected_size'];
    final extras = json['selected_extras'];
    return OrderLine(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      basePrice: (json['base_price'] as num?)?.toDouble() ?? 0,
      selectedSize: size is Map<String, dynamic>
          ? OrderLineSize.fromJson(size)
          : null,
      selectedExtras: extras is List
          ? extras
              .whereType<Map<String, dynamic>>()
              .map(OrderLineExtra.fromJson)
              .toList(growable: false)
          : const [],
      specialInstructions: json['special_instructions'] as String? ?? '',
      itemTotal: (json['item_total'] as num?)?.toDouble() ?? 0,
    );
  }
}

enum OrderStatus { newOrder, preparing, ready, completed, delivered, cancelled }

OrderStatus parseOrderStatus(String? raw) {
  switch (raw) {
    case 'preparing':
      return OrderStatus.preparing;
    case 'ready':
      return OrderStatus.ready;
    case 'completed':
      return OrderStatus.completed;
    case 'delivered':
      return OrderStatus.delivered;
    case 'cancelled':
      return OrderStatus.cancelled;
    case 'new':
    default:
      return OrderStatus.newOrder;
  }
}

enum PaymentStatus { pending, paid, failed }

PaymentStatus parsePaymentStatus(String? raw) {
  switch (raw) {
    case 'paid':
      return PaymentStatus.paid;
    case 'failed':
      return PaymentStatus.failed;
    case 'pending':
    default:
      return PaymentStatus.pending;
  }
}

class Order {
  const Order({
    required this.id,
    required this.restaurantId,
    required this.orderNumber,
    required this.status,
    required this.orderType,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail = '',
    this.deliveryAddress = '',
    this.deliveryNotes = '',
    this.items = const [],
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    this.paymentIntentId = '',
    required this.paymentStatus,
    this.specialInstructions = '',
    this.estimatedReadyTime,
    required this.createdAt,
    this.restaurantPhone = '',
    this.restaurantName = '',
  });

  final String id;
  final String restaurantId;
  final String orderNumber;
  final OrderStatus status;
  final String orderType;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final String deliveryAddress;
  final String deliveryNotes;
  final List<OrderLine> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String paymentIntentId;
  final PaymentStatus paymentStatus;
  final String specialInstructions;
  final DateTime? estimatedReadyTime;
  final DateTime createdAt;
  final String restaurantPhone;
  final String restaurantName;

  bool get isDelivery => orderType == 'delivery';

  factory Order.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    final eta = json['estimated_ready_time'] as String?;
    final created = json['created_at'] as String?;
    return Order(
      id: json['id'] as String? ?? '',
      restaurantId: json['restaurant_id'] as String? ?? '',
      orderNumber: json['order_number'] as String? ?? '',
      status: parseOrderStatus(json['status'] as String?),
      orderType: json['order_type'] as String? ?? 'pickup',
      customerName: json['customer_name'] as String? ?? '',
      customerPhone: json['customer_phone'] as String? ?? '',
      customerEmail: json['customer_email'] as String? ?? '',
      deliveryAddress: json['delivery_address'] as String? ?? '',
      deliveryNotes: json['delivery_notes'] as String? ?? '',
      items: items is List
          ? items
              .whereType<Map<String, dynamic>>()
              .map(OrderLine.fromJson)
              .toList(growable: false)
          : const [],
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num?)?.toDouble() ?? 0,
      paymentIntentId: json['payment_intent_id'] as String? ?? '',
      paymentStatus: parsePaymentStatus(json['payment_status'] as String?),
      specialInstructions: json['special_instructions'] as String? ?? '',
      estimatedReadyTime: eta != null ? DateTime.tryParse(eta) : null,
      createdAt: created != null
          ? (DateTime.tryParse(created) ?? DateTime.now())
          : DateTime.now(),
      restaurantPhone: json['restaurant_phone'] as String? ?? '',
      restaurantName: json['restaurant_name'] as String? ?? '',
    );
  }
}
