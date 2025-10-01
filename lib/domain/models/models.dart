enum ProductSize { small, medium, large }

extension ProductSizeExtension on ProductSize {
  String get key {
    switch (this) {
      case ProductSize.small:
        return 'S';
      case ProductSize.medium:
        return 'M';
      case ProductSize.large:
        return 'L';
    }
  }

  String get nameAr {
    switch (this) {
      case ProductSize.small:
        return 'صغير';
      case ProductSize.medium:
        return 'وسط';
      case ProductSize.large:
        return 'كبير';
    }
  }

  String get nameEn {
    switch (this) {
      case ProductSize.small:
        return 'Small';
      case ProductSize.medium:
        return 'Medium';
      case ProductSize.large:
        return 'Large';
    }
  }
}

class Category {
  final String id;
  final String nameAr;
  final String nameEn;
  final DateTime createdAt;

  Category({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.createdAt,
  });

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as String,
      nameAr: map['name_ar'] as String,
      nameEn: map['name_en'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name_ar': nameAr,
      'name_en': nameEn,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Category copyWith({
    String? id,
    String? nameAr,
    String? nameEn,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class AddOn {
  final String id;
  final String nameAr;
  final String nameEn;
  final double price;
  final DateTime createdAt;

  AddOn({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.price,
    required this.createdAt,
  });

  factory AddOn.fromMap(Map<String, dynamic> map) {
    return AddOn(
      id: map['id'] as String,
      nameAr: map['name_ar'] as String,
      nameEn: map['name_en'] as String,
      price: (map['price'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name_ar': nameAr,
      'name_en': nameEn,
      'price': price,
      'created_at': createdAt.toIso8601String(),
    };
  }

  AddOn copyWith({
    String? id,
    String? nameAr,
    String? nameEn,
    double? price,
    DateTime? createdAt,
  }) {
    return AddOn(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      price: price ?? this.price,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class Product {
  final String id;
  final String nameAr;
  final String nameEn;
  final String categoryId;
  final double priceSmall;
  final double priceMedium;
  final double priceLarge;
  final String? imagePath;
  final DateTime createdAt;
  final List<String> availableAddonIds;

  Product({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.categoryId,
    required this.priceSmall,
    required this.priceMedium,
    required this.priceLarge,
    this.imagePath,
    required this.createdAt,
    this.availableAddonIds = const [],
  });

  double getPriceForSize(ProductSize size) {
    switch (size) {
      case ProductSize.small:
        return priceSmall;
      case ProductSize.medium:
        return priceMedium;
      case ProductSize.large:
        return priceLarge;
    }
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as String,
      nameAr: map['name_ar'] as String,
      nameEn: map['name_en'] as String,
      categoryId: map['category_id'] as String,
      priceSmall: (map['price_small'] as num).toDouble(),
      priceMedium: (map['price_medium'] as num).toDouble(),
      priceLarge: (map['price_large'] as num).toDouble(),
      imagePath: map['image_path'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name_ar': nameAr,
      'name_en': nameEn,
      'category_id': categoryId,
      'price_small': priceSmall,
      'price_medium': priceMedium,
      'price_large': priceLarge,
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Product copyWith({
    String? id,
    String? nameAr,
    String? nameEn,
    String? categoryId,
    double? priceSmall,
    double? priceMedium,
    double? priceLarge,
    String? imagePath,
    DateTime? createdAt,
    List<String>? availableAddonIds,
  }) {
    return Product(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      categoryId: categoryId ?? this.categoryId,
      priceSmall: priceSmall ?? this.priceSmall,
      priceMedium: priceMedium ?? this.priceMedium,
      priceLarge: priceLarge ?? this.priceLarge,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      availableAddonIds: availableAddonIds ?? this.availableAddonIds,
    );
  }
}

class CartItem {
  final String id;
  final Product product;
  final ProductSize size;
  final int quantity;
  final List<AddOn> selectedAddons;

  CartItem({
    required this.id,
    required this.product,
    required this.size,
    required this.quantity,
    required this.selectedAddons,
  });

  double get totalPrice {
    final basePrice = product.getPriceForSize(size);
    final addonsPrice =
        selectedAddons.fold<double>(0, (sum, addon) => sum + addon.price);
    return (basePrice + addonsPrice) * quantity;
  }

  CartItem copyWith({
    String? id,
    Product? product,
    ProductSize? size,
    int? quantity,
    List<AddOn>? selectedAddons,
  }) {
    return CartItem(
      id: id ?? this.id,
      product: product ?? this.product,
      size: size ?? this.size,
      quantity: quantity ?? this.quantity,
      selectedAddons: selectedAddons ?? this.selectedAddons,
    );
  }
}

class Order {
  final String id;
  final double total;
  final double cashReceived;
  final double changeAmount;
  final DateTime createdAt;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.total,
    required this.cashReceived,
    required this.changeAmount,
    required this.createdAt,
    required this.items,
  });

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'] as String,
      total: (map['total'] as num).toDouble(),
      cashReceived: (map['cash_received'] as num).toDouble(),
      changeAmount: (map['change_amount'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
      items: [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'total': total,
      'cash_received': cashReceived,
      'change_amount': changeAmount,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class OrderItem {
  final String id;
  final String orderId;
  final String productId;
  final String productNameAr;
  final String productNameEn;
  final ProductSize size;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final List<OrderItemAddon> addons;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.productNameAr,
    required this.productNameEn,
    required this.size,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.addons,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'] as String,
      orderId: map['order_id'] as String,
      productId: map['product_id'] as String,
      productNameAr: map['product_name_ar'] as String,
      productNameEn: map['product_name_en'] as String,
      size: ProductSize.values.firstWhere((s) => s.key == map['size']),
      quantity: map['quantity'] as int,
      unitPrice: (map['unit_price'] as num).toDouble(),
      totalPrice: (map['total_price'] as num).toDouble(),
      addons: [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'product_name_ar': productNameAr,
      'product_name_en': productNameEn,
      'size': size.key,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': totalPrice,
    };
  }
}

class OrderItemAddon {
  final String id;
  final String orderItemId;
  final String addonNameAr;
  final String addonNameEn;
  final double price;

  OrderItemAddon({
    required this.id,
    required this.orderItemId,
    required this.addonNameAr,
    required this.addonNameEn,
    required this.price,
  });

  factory OrderItemAddon.fromMap(Map<String, dynamic> map) {
    return OrderItemAddon(
      id: map['id'] as String,
      orderItemId: map['order_item_id'] as String,
      addonNameAr: map['addon_name_ar'] as String,
      addonNameEn: map['addon_name_en'] as String,
      price: (map['price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_item_id': orderItemId,
      'addon_name_ar': addonNameAr,
      'addon_name_en': addonNameEn,
      'price': price,
    };
  }
}
