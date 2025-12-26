import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'models/user.dart';
import 'models/menu_item.dart';
import 'models/cart_item.dart';
import 'models/feedback.dart';
import 'models/order.dart';

class DatabaseHelper {
  static final _databaseName = "food_ordering.db";
  static final _databaseVersion = 5;

  // Tables
  static final userTable = 'tbl_user';
  static final menuTable = 'tbl_menu';
  static final cartTable = 'tbl_cart';
  static final feedbackTable = 'tbl_feedback';

  // Singleton
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _db;
  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $userTable (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            email TEXT,
            password TEXT,
            category TEXT,
            phone TEXT,
            address TEXT,
            securityQuestion TEXT,
            securityAnswer TEXT,
            imagePath TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE $menuTable (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            category TEXT,
            price REAL,
            description TEXT,
            tag TEXT,
            imagePath TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE tbl_cart (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  userId INTEGER,
  menuItemId INTEGER,
  quantity INTEGER,
  portion TEXT
)

        ''');

        await db.execute('''
          CREATE TABLE $feedbackTable (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId INTEGER,
            userName TEXT,
            orderId TEXT,
            rating INTEGER,
            comment TEXT,
            recipientType TEXT,
            recipientId INTEGER,
            date TEXT
          )
        ''');
        // Orders table
        await db.execute('''
          CREATE TABLE tbl_orders (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId INTEGER,
            orderNumber TEXT,
            date TEXT,
            items TEXT,
            status TEXT,
            paymentStatus TEXT,
            estPrepMinutes INTEGER,
            estDeliveryMinutes INTEGER
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 3) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS tbl_orders (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              userId INTEGER,
              orderNumber TEXT,
              date TEXT,
              items TEXT,
              status TEXT,
              paymentStatus TEXT,
              estPrepMinutes INTEGER,
              estDeliveryMinutes INTEGER
            )
          ''');
        }
        if (oldVersion < 4) {
          // add paymentStatus column for new schema
          try {
            await db.execute("ALTER TABLE tbl_orders ADD COLUMN paymentStatus TEXT DEFAULT 'Paid'");
          } catch (e) {
            // ignore if column already exists
          }
        }
        if (oldVersion < 5) {
          // add recipient columns to feedback table
          try {
            await db.execute("ALTER TABLE $feedbackTable ADD COLUMN recipientType TEXT DEFAULT 'System'");
          } catch (e) {}
          try {
            await db.execute("ALTER TABLE $feedbackTable ADD COLUMN recipientId INTEGER");
          } catch (e) {}
        }
      },
    );
  }

  // ================= Users =================

  Future<User?> getUserById(int id) async {
    final db = await database;
    final res = await db.query(userTable, where: 'id = ?', whereArgs: [id]);
    if (res.isNotEmpty) return User.fromMap(res.first);
    return null;
  }

  Future<int> insertUser(User user) async {
    final db = await database;
    final data = user.toMap()..remove('id');
    return await db.insert(userTable, data);
  }

  Future<User?> getUserByEmailPassword(String email, String password) async {
    final db = await database;
    final res = await db.query(
      userTable,
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (res.isNotEmpty) return User.fromMap(res.first);
    return null;
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final res = await db.query(
      userTable,
      where: 'email = ?',
      whereArgs: [email],
    );
    if (res.isNotEmpty) return User.fromMap(res.first);
    return null;
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update(
      userTable,
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<List<User>> getAllUsers() async {
    final db = await database;
    final res = await db.query(userTable);
    return res.map((e) => User.fromMap(e)).toList();
  }

  Future<int> updateUserProfileImage(int userId, String imagePath) async {
  final db = await database;
  return await db.update(
    'users',
    {'imageUrl': imagePath},
    where: 'id = ?',
    whereArgs: [userId],
  );
}


  // In DatabaseHelper class
  Future<int> deleteUser(int id) async {
    final db = await database;
    return await db.delete(userTable, where: 'id = ?', whereArgs: [id]);
  }

  // ================= Menu Items =================

  Future<int> insertMenuItem(MenuItem item) async {
    final db = await database;
    final data = item.toMap()..remove('id');
    return await db.insert(menuTable, data);
  }

  Future<int> updateMenuItem(MenuItem item) async {
    final db = await database;
    return await db.update(
      menuTable,
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteMenuItem(int id) async {
    final db = await database;
    return await db.delete(menuTable, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<MenuItem>> getAllMenuItems() async {
    final db = await database;
    final res = await db.query(menuTable);
    return res.map((e) => MenuItem.fromMap(e)).toList();
  }

  // Optional: Get menu items by category (for menu grouping)
  Future<List<MenuItem>> getMenuItemsByCategory(String category) async {
    final db = await database;
    final res = await db.query(
      menuTable,
      where: 'category = ?',
      whereArgs: [category],
    );
    return res.map((e) => MenuItem.fromMap(e)).toList();
  }

  // ================= Cart =================

  Future<int> insertCartItem(CartItem item) async {
    final db = await database;
    final data = item.toMap()..remove('id');
    return await db.insert(cartTable, data);
  }

  Future<List<CartItem>> getCartItemsByUser(int userId) async {
    final db = await database;
    final res = await db.query(
      cartTable,
      where: 'userId = ?',
      whereArgs: [userId],
    );
    return res.map((e) => CartItem.fromMap(e)).toList();
  }

  Future<int> clearCartByUser(int userId) async {
    final db = await database;
    return await db.delete(cartTable, where: 'userId = ?', whereArgs: [userId]);
  }

  Future<int> updateCartItem(CartItem item) async {
    final db = await database;
    return await db.update(
      cartTable,
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteCartItem(int id) async {
    final db = await database;
    return await db.delete(cartTable, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<CartItem>> getAllCartItems() async {
    final db = await database;
    final res = await db.query(cartTable);
    return res.map((e) => CartItem.fromMap(e)).toList();
  }

  Future<int> clearCart() async {
    final db = await database;
    return await db.delete(cartTable);
  }

  // Get all cart items for a specific user
  Future<List<CartItem>> getAllCartItemsByUser(int userId) async {
    final db = await database;
    final res = await db.query(
      cartTable,
      where: 'userId = ?',
      whereArgs: [userId],
    );
    return res.map((e) => CartItem.fromMap(e)).toList();
  }

  // ================= Feedback =================

  Future<int> insertFeedback(FeedbackEntry fb) async {
    final db = await database;
    final data = fb.toMap()..remove('id');
    return await db.insert(feedbackTable, data);
  }

  Future<List<FeedbackEntry>> getAllFeedbacks() async {
    final db = await database;
    final res = await db.query(feedbackTable, orderBy: 'date DESC');
    return res.map((e) => FeedbackEntry.fromMap(e)).toList();
  }

  // ================= Orders =================

  Future<int> insertOrder(Order order) async {
    final db = await database;
    final data = order.toMap()..remove('id');
    return await db.insert('tbl_orders', data);
  }

  Future<List<Order>> getOrdersByUser(int userId) async {
    final db = await database;
    final res = await db.query(
      'tbl_orders',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    return res.map((e) => Order.fromMap(e)).toList();
  }

  Future<int> updateOrder(Order order) async {
    final db = await database;
    return await db.update(
      'tbl_orders',
      order.toMap(),
      where: 'id = ?',
      whereArgs: [order.id],
    );
  }

  Future<int> updateOrderStatus(int id, String status) async {
    final db = await database;
    return await db.update('tbl_orders', {'status': status}, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> cancelOrder(int id) async {
    return await updateOrderStatus(id, 'Cancelled');
  }

  Future<List<Order>> getAllOrders() async {
    final db = await database;
    final res = await db.query('tbl_orders', orderBy: 'date DESC');
    return res.map((e) => Order.fromMap(e)).toList();
  }
}
