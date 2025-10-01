import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('kasheir.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final appDir = await getApplicationDocumentsDirectory();
    final dbPath = join(appDir.path, 'kasheir', filePath);

    // Create directory if it doesn't exist
    await Directory(dirname(dbPath)).create(recursive: true);

    return await databaseFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: _createDB,
      ),
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Categories table
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name_ar TEXT NOT NULL,
        name_en TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Add-ons table
    await db.execute('''
      CREATE TABLE addons (
        id TEXT PRIMARY KEY,
        name_ar TEXT NOT NULL,
        name_en TEXT NOT NULL,
        price REAL NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Products table
    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name_ar TEXT NOT NULL,
        name_en TEXT NOT NULL,
        category_id TEXT NOT NULL,
        price_small REAL NOT NULL,
        price_medium REAL NOT NULL,
        price_large REAL NOT NULL,
        image_path TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE
      )
    ''');

    // Product add-ons relation table
    await db.execute('''
      CREATE TABLE product_addons (
        product_id TEXT NOT NULL,
        addon_id TEXT NOT NULL,
        PRIMARY KEY (product_id, addon_id),
        FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE CASCADE,
        FOREIGN KEY (addon_id) REFERENCES addons (id) ON DELETE CASCADE
      )
    ''');

    // Orders table
    await db.execute('''
      CREATE TABLE orders (
        id TEXT PRIMARY KEY,
        total REAL NOT NULL,
        cash_received REAL NOT NULL,
        change_amount REAL NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Order items table
    await db.execute('''
      CREATE TABLE order_items (
        id TEXT PRIMARY KEY,
        order_id TEXT NOT NULL,
        product_id TEXT NOT NULL,
        product_name_ar TEXT NOT NULL,
        product_name_en TEXT NOT NULL,
        size TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        unit_price REAL NOT NULL,
        total_price REAL NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
    ''');

    // Order item add-ons table
    await db.execute('''
      CREATE TABLE order_item_addons (
        id TEXT PRIMARY KEY,
        order_item_id TEXT NOT NULL,
        addon_name_ar TEXT NOT NULL,
        addon_name_en TEXT NOT NULL,
        price REAL NOT NULL,
        FOREIGN KEY (order_item_id) REFERENCES order_items (id) ON DELETE CASCADE
      )
    ''');

    // Insert default data
    await _insertDefaultData(db);
  }

  Future<void> _insertDefaultData(Database db) async {
    // Default categories
    await db.insert('categories', {
      'id': '1',
      'name_ar': 'عصاير',
      'name_en': 'Juices',
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('categories', {
      'id': '2',
      'name_ar': 'مهلبية',
      'name_en': 'Mahalabia',
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('categories', {
      'id': '3',
      'name_ar': 'شيكولاتات',
      'name_en': 'Chocolates',
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('categories', {
      'id': '4',
      'name_ar': 'فرايحي',
      'name_en': 'Refreshments',
      'created_at': DateTime.now().toIso8601String(),
    });

    // Default add-ons
    await db.insert('addons', {
      'id': '1',
      'name_ar': 'مكسرات',
      'name_en': 'Nuts',
      'price': 5.0,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('addons', {
      'id': '2',
      'name_ar': 'شيكولاتا',
      'name_en': 'Chocolate',
      'price': 3.0,
      'created_at': DateTime.now().toIso8601String(),
    });

    // Sample products
    await db.insert('products', {
      'id': '1',
      'name_ar': 'عصير برتقال',
      'name_en': 'Orange Juice',
      'category_id': '1',
      'price_small': 15.0,
      'price_medium': 20.0,
      'price_large': 25.0,
      'image_path': null,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('products', {
      'id': '2',
      'name_ar': 'عصير فراولة',
      'name_en': 'Strawberry Juice',
      'category_id': '1',
      'price_small': 18.0,
      'price_medium': 23.0,
      'price_large': 28.0,
      'image_path': null,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> close() async {
    final db = await instance.database;
    await db.close();
  }
}
