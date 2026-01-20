import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../models/shop_config.dart';
import '../models/debtor.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('shoplite.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2, // Incremented version
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Simple strategy for now: drop and recreate or add columns
      // Since it's a dev build, dropping is easier, but let's be professional
      await db.execute('DROP TABLE IF EXISTS products');
      await db.execute('DROP TABLE IF EXISTS product_units');
      await db.execute('DROP TABLE IF EXISTS sales');
      await db.execute('DROP TABLE IF EXISTS sale_items');
      await db.execute('DROP TABLE IF EXISTS shop_config');
      await _createDB(db, newVersion);
    }
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT,
        currentStock REAL DEFAULT 0,
        minStock REAL DEFAULT 5,
        unitType TEXT DEFAULT 'units'
      )
    ''');

    await db.execute('''
      CREATE TABLE product_units (
        productId TEXT NOT NULL,
        label TEXT NOT NULL,
        price REAL NOT NULL,
        valueInBase REAL DEFAULT 1.0,
        FOREIGN KEY (productId) REFERENCES products (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE sales (
        id TEXT PRIMARY KEY,
        dateTime TEXT NOT NULL,
        totalAmount REAL NOT NULL,
        paymentMethod INTEGER NOT NULL,
        paymentStatus INTEGER NOT NULL,
        customerPhone TEXT,
        transactionRef TEXT,
        debtorId TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE sale_items (
        saleId TEXT NOT NULL,
        productId TEXT NOT NULL,
        productName TEXT NOT NULL,
        unitLabel TEXT NOT NULL,
        pricePerUnit REAL NOT NULL,
        quantity INTEGER NOT NULL,
        baseValue REAL DEFAULT 1.0,
        FOREIGN KEY (saleId) REFERENCES sales (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE debtors (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        totalOwed REAL DEFAULT 0,
        lastDebtDate TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE debt_records (
        id TEXT PRIMARY KEY,
        debtorId TEXT NOT NULL,
        saleId TEXT,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        isSettled INTEGER DEFAULT 0,
        FOREIGN KEY (debtorId) REFERENCES debtors (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE shop_config (
        id INTEGER PRIMARY KEY DEFAULT 1,
        shopName TEXT NOT NULL,
        ownerName TEXT NOT NULL,
        phoneNumber TEXT NOT NULL,
        mpesaTill TEXT,
        mpesaPaybill TEXT,
        bankAccount TEXT,
        pin TEXT NOT NULL
      )
    ''');
  }

  // Shop Config Methods
  Future<void> saveConfig(ShopConfig config) async {
    final db = await instance.database;
    await db.insert('shop_config', config.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<ShopConfig?> getConfig() async {
    final db = await instance.database;
    final maps = await db.query('shop_config', where: 'id = 1');
    if (maps.isNotEmpty) {
      return ShopConfig.fromMap(maps.first);
    }
    return null;
  }

  // Product Methods
  Future<void> addProduct(Product product) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      await txn.insert('products', product.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
      // Clean up old units
      await txn.delete('product_units', where: 'productId = ?', whereArgs: [product.id]);
      for (var unit in product.units) {
        await txn.insert('product_units', unit.toMap(product.id));
      }
    });
  }

  Future<List<Product>> getProducts() async {
    final db = await instance.database;
    final productMaps = await db.query('products');
    List<Product> products = [];
    for (var pMap in productMaps) {
      final unitMaps = await db.query('product_units',
          where: 'productId = ?', whereArgs: [pMap['id']]);
      final units = unitMaps.map((u) => PriceUnit.fromMap(u)).toList();
      products.add(Product.fromMap(pMap, units));
    }
    return products;
  }

  // Sale Methods
  Future<void> saveSale(Sale sale) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      await txn.insert('sales', sale.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
      for (var item in sale.items) {
        await txn.insert('sale_items', item.toMap(sale.id));
        // Deduct stock
        await txn.rawUpdate(
          'UPDATE products SET currentStock = currentStock - ? WHERE id = ?',
          [item.baseValue * item.quantity, item.productId]
        );
      }
    });
  }

  Future<List<Sale>> getSales() async {
    final db = await instance.database;
    final saleMaps = await db.query('sales', orderBy: 'dateTime DESC');
    List<Sale> sales = [];
    for (var sMap in saleMaps) {
      final itemMaps = await db.query('sale_items',
          where: 'saleId = ?', whereArgs: [sMap['id']]);
      final items = itemMaps.map((i) => SaleItem.fromMap(i)).toList();
      sales.add(Sale.fromMap(sMap, items));
    }
    return sales;
  }

  // Debtor Methods
  Future<void> saveDebtor(Debtor debtor) async {
    final db = await instance.database;
    await db.insert('debtors', debtor.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> addDebtRecord(DebtRecord record) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      await txn.insert('debt_records', record.toMap());
      await txn.rawUpdate(
        'UPDATE debtors SET totalOwed = totalOwed + ?, lastDebtDate = ? WHERE id = ?',
        [record.amount, record.date.toIso8601String(), record.debtorId]
      );
    });
  }

  Future<List<Debtor>> getDebtors() async {
    final db = await instance.database;
    final maps = await db.query('debtors', orderBy: 'name ASC');
    List<Debtor> debtors = [];
    for (var dMap in maps) {
      final records = await db.query('debt_records', where: 'debtorId = ?', whereArgs: [dMap['id']]);
      debtors.add(Debtor.fromMap(dMap, records.map((r) => DebtRecord.fromMap(r)).toList()));
    }
    return debtors;
  }

  Future<void> settleDebt(String debtorId, double amountPaid) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      await txn.insert('debt_records', DebtRecord(
        id: 'PAY${DateTime.now().millisecondsSinceEpoch}',
        debtorId: debtorId,
        saleId: 'PAYMENT',
        amount: -amountPaid,
        date: DateTime.now(),
        isSettled: true,
      ).toMap());
      await txn.rawUpdate(
        'UPDATE debtors SET totalOwed = totalOwed - ? WHERE id = ?',
        [amountPaid, debtorId]
      );
    });
  }

  Future<void> deleteProduct(String id) async {
    final db = await instance.database;
    await db.delete('product_units', where: 'productId = ?', whereArgs: [id]);
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }
}
