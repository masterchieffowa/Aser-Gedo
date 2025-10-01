import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';
import '../../core/database/database_helper.dart';
import '../../domain/models/models.dart';

class CategoryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final _uuid = const Uuid();

  Future<List<Category>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query('categories', orderBy: 'name_ar ASC');
    return maps.map((map) => Category.fromMap(map)).toList();
  }

  Future<Category?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query('categories', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Category.fromMap(maps.first);
  }

  Future<String> create(String nameAr, String nameEn) async {
    final db = await _dbHelper.database;
    final id = _uuid.v4();
    await db.insert('categories', {
      'id': id,
      'name_ar': nameAr,
      'name_en': nameEn,
      'created_at': DateTime.now().toIso8601String(),
    });
    return id;
  }

  Future<void> update(Category category) async {
    final db = await _dbHelper.database;
    await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await _dbHelper.database;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}

class AddOnRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final _uuid = const Uuid();

  Future<List<AddOn>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query('addons', orderBy: 'name_ar ASC');
    return maps.map((map) => AddOn.fromMap(map)).toList();
  }

  Future<AddOn?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query('addons', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return AddOn.fromMap(maps.first);
  }

  Future<String> create(String nameAr, String nameEn, double price) async {
    final db = await _dbHelper.database;
    final id = _uuid.v4();
    await db.insert('addons', {
      'id': id,
      'name_ar': nameAr,
      'name_en': nameEn,
      'price': price,
      'created_at': DateTime.now().toIso8601String(),
    });
    return id;
  }

  Future<void> update(AddOn addon) async {
    final db = await _dbHelper.database;
    await db.update(
      'addons',
      addon.toMap(),
      where: 'id = ?',
      whereArgs: [addon.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await _dbHelper.database;
    await db.delete('addons', where: 'id = ?', whereArgs: [id]);
  }
}

class ProductRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final _uuid = const Uuid();

  Future<List<Product>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query('products', orderBy: 'name_ar ASC');
    final products = <Product>[];

    for (var map in maps) {
      final product = Product.fromMap(map);
      final addonIds = await _getProductAddonIds(product.id);
      products.add(product.copyWith(availableAddonIds: addonIds));
    }

    return products;
  }

  Future<List<Product>> getByCategory(String categoryId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'products',
      where: 'category_id = ?',
      whereArgs: [categoryId],
      orderBy: 'name_ar ASC',
    );

    final products = <Product>[];
    for (var map in maps) {
      final product = Product.fromMap(map);
      final addonIds = await _getProductAddonIds(product.id);
      products.add(product.copyWith(availableAddonIds: addonIds));
    }

    return products;
  }

  Future<List<String>> _getProductAddonIds(String productId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'product_addons',
      where: 'product_id = ?',
      whereArgs: [productId],
    );
    return maps.map((m) => m['addon_id'] as String).toList();
  }

  Future<String> create({
    required String nameAr,
    required String nameEn,
    required String categoryId,
    required double priceSmall,
    required double priceMedium,
    required double priceLarge,
    String? imagePath,
    List<String> addonIds = const [],
  }) async {
    final db = await _dbHelper.database;
    final id = _uuid.v4();

    await db.insert('products', {
      'id': id,
      'name_ar': nameAr,
      'name_en': nameEn,
      'category_id': categoryId,
      'price_small': priceSmall,
      'price_medium': priceMedium,
      'price_large': priceLarge,
      'image_path': imagePath,
      'created_at': DateTime.now().toIso8601String(),
    });

    for (var addonId in addonIds) {
      await db.insert('product_addons', {
        'product_id': id,
        'addon_id': addonId,
      });
    }

    return id;
  }

  Future<void> update(Product product, List<String> addonIds) async {
    final db = await _dbHelper.database;

    await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );

    // Update addons
    await db.delete('product_addons',
        where: 'product_id = ?', whereArgs: [product.id]);
    for (var addonId in addonIds) {
      await db.insert('product_addons', {
        'product_id': product.id,
        'addon_id': addonId,
      });
    }
  }

  Future<void> delete(String id) async {
    final db = await _dbHelper.database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }
}

class OrderRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final _uuid = const Uuid();

  Future<List<Order>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query('orders', orderBy: 'created_at DESC');
    final orders = <Order>[];

    for (var map in maps) {
      final order = Order.fromMap(map);
      final items = await _getOrderItems(order.id);
      orders.add(Order(
        id: order.id,
        total: order.total,
        cashReceived: order.cashReceived,
        changeAmount: order.changeAmount,
        createdAt: order.createdAt,
        items: items,
      ));
    }

    return orders;
  }

  Future<List<Order>> getByDateRange(DateTime start, DateTime end) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'orders',
      where: 'created_at BETWEEN ? AND ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'created_at DESC',
    );

    final orders = <Order>[];
    for (var map in maps) {
      final order = Order.fromMap(map);
      final items = await _getOrderItems(order.id);
      orders.add(Order(
        id: order.id,
        total: order.total,
        cashReceived: order.cashReceived,
        changeAmount: order.changeAmount,
        createdAt: order.createdAt,
        items: items,
      ));
    }

    return orders;
  }

  Future<List<OrderItem>> _getOrderItems(String orderId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );

    final items = <OrderItem>[];
    for (var map in maps) {
      final item = OrderItem.fromMap(map);
      final addons = await _getOrderItemAddons(item.id);
      items.add(OrderItem(
        id: item.id,
        orderId: item.orderId,
        productId: item.productId,
        productNameAr: item.productNameAr,
        productNameEn: item.productNameEn,
        size: item.size,
        quantity: item.quantity,
        unitPrice: item.unitPrice,
        totalPrice: item.totalPrice,
        addons: addons,
      ));
    }

    return items;
  }

  Future<List<OrderItemAddon>> _getOrderItemAddons(String orderItemId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'order_item_addons',
      where: 'order_item_id = ?',
      whereArgs: [orderItemId],
    );
    return maps.map((m) => OrderItemAddon.fromMap(m)).toList();
  }

  Future<String> create({
    required List<CartItem> cartItems,
    required double cashReceived,
  }) async {
    final db = await _dbHelper.database;
    final orderId = _uuid.v4();

    double total = cartItems.fold(0, (sum, item) => sum + item.totalPrice);
    double change = cashReceived - total;

    await db.insert('orders', {
      'id': orderId,
      'total': total,
      'cash_received': cashReceived,
      'change_amount': change,
      'created_at': DateTime.now().toIso8601String(),
    });

    for (var cartItem in cartItems) {
      final orderItemId = _uuid.v4();
      final basePrice = cartItem.product.getPriceForSize(cartItem.size);
      final addonsPrice =
          cartItem.selectedAddons.fold<double>(0, (sum, a) => sum + a.price);
      final unitPrice = basePrice + addonsPrice;

      await db.insert('order_items', {
        'id': orderItemId,
        'order_id': orderId,
        'product_id': cartItem.product.id,
        'product_name_ar': cartItem.product.nameAr,
        'product_name_en': cartItem.product.nameEn,
        'size': cartItem.size.key,
        'quantity': cartItem.quantity,
        'unit_price': unitPrice,
        'total_price': cartItem.totalPrice,
      });

      for (var addon in cartItem.selectedAddons) {
        await db.insert('order_item_addons', {
          'id': _uuid.v4(),
          'order_item_id': orderItemId,
          'addon_name_ar': addon.nameAr,
          'addon_name_en': addon.nameEn,
          'price': addon.price,
        });
      }
    }

    return orderId;
  }

  Future<Map<String, dynamic>> getDailySummary(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final orders = await getByDateRange(startOfDay, endOfDay);

    final totalSales =
        orders.fold<double>(0, (sum, order) => sum + order.total);
    final orderCount = orders.length;

    return {
      'date': date,
      'total_sales': totalSales,
      'order_count': orderCount,
      'orders': orders,
    };
  }
}
