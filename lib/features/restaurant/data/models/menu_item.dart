class ItemSize {
  const ItemSize({
    required this.id,
    required this.name,
    required this.priceModifier,
    required this.isDefault,
  });

  final String id;
  final String name;
  final double priceModifier;
  final bool isDefault;

  factory ItemSize.fromJson(Map<String, dynamic> json) => ItemSize(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        priceModifier: (json['price_modifier'] as num?)?.toDouble() ?? 0,
        isDefault: json['is_default'] as bool? ?? false,
      );
}

class ItemExtra {
  const ItemExtra({
    required this.id,
    required this.name,
    required this.price,
    required this.isAvailable,
  });

  final String id;
  final String name;
  final double price;
  final bool isAvailable;

  factory ItemExtra.fromJson(Map<String, dynamic> json) => ItemExtra(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0,
        isAvailable: json['is_available'] as bool? ?? true,
      );
}

class MenuItem {
  const MenuItem({
    required this.id,
    required this.restaurantId,
    this.categoryId,
    required this.name,
    this.description = '',
    required this.basePrice,
    this.imageUrl = '',
    this.isAvailable = true,
    this.isFeatured = false,
    this.displayOrder = 0,
    this.sizes = const [],
    this.extras = const [],
  });

  final String id;
  final String restaurantId;
  final String? categoryId;
  final String name;
  final String description;
  final double basePrice;
  final String imageUrl;
  final bool isAvailable;
  final bool isFeatured;
  final int displayOrder;
  final List<ItemSize> sizes;
  final List<ItemExtra> extras;

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    final sizes = json['sizes'];
    final extras = json['extras'];
    return MenuItem(
      id: json['id'] as String? ?? '',
      restaurantId: json['restaurant_id'] as String? ?? '',
      categoryId: json['category_id'] as String?,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      basePrice: (json['base_price'] as num?)?.toDouble() ?? 0,
      imageUrl: json['image_url'] as String? ?? '',
      isAvailable: json['is_available'] as bool? ?? true,
      isFeatured: json['is_featured'] as bool? ?? false,
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
      sizes: sizes is List
          ? sizes
              .whereType<Map<String, dynamic>>()
              .map(ItemSize.fromJson)
              .toList(growable: false)
          : const [],
      extras: extras is List
          ? extras
              .whereType<Map<String, dynamic>>()
              .map(ItemExtra.fromJson)
              .toList(growable: false)
          : const [],
    );
  }

  ItemSize? get defaultSize {
    if (sizes.isEmpty) return null;
    return sizes.firstWhere(
      (s) => s.isDefault,
      orElse: () => sizes.first,
    );
  }
}

class MenuCategory {
  const MenuCategory({
    required this.id,
    required this.name,
    this.description = '',
    this.imageUrl = '',
    this.displayOrder = 0,
    this.items = const [],
  });

  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final int displayOrder;
  final List<MenuItem> items;

  factory MenuCategory.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    return MenuCategory(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
      items: items is List
          ? items
              .whereType<Map<String, dynamic>>()
              .map(MenuItem.fromJson)
              .toList(growable: false)
          : const [],
    );
  }
}
