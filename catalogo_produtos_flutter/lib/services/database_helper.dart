import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import '../models/product.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'produtos.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE produtos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        preco REAL NOT NULL,
        descricao TEXT NOT NULL
      )
    ''');
  }

  // Insert a product
  Future<int> insertProduct(Product product) async {
    final db = await database;
    return await db.insert('produtos', product.toMap());
  }

  // Get all products
  Future<List<Product>> getAllProducts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('produtos');

    return List.generate(maps.length, (i) {
      return Product.fromMap(maps[i]);
    });
  }

  // Get a specific product by id
  Future<Product?> getProduct(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'produtos',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Product.fromMap(maps.first);
    }
    return null;
  }

  // Update a product
  Future<int> updateProduct(Product product) async {
    final db = await database;
    return await db.update(
      'produtos',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  // Delete a product
  Future<int> deleteProduct(int id) async {
    final db = await database;
    return await db.delete('produtos', where: 'id = ?', whereArgs: [id]);
  }

  // Clear all products
  Future<int> clearAllProducts() async {
    final db = await database;
    return await db.delete('produtos');
  }

  // Check if database is empty
  Future<bool> isEmpty() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM produtos');
    final count = Sqflite.firstIntValue(result) ?? 0;
    return count == 0;
  }

  // Close database
  Future<void> close() async {
    final db = await database;
    db.close();
  }

  // Insert multiple products (useful for API sync)
  Future<void> insertProducts(List<Product> products) async {
    final db = await database;
    final batch = db.batch();

    for (final product in products) {
      batch.insert('produtos', product.toMap());
    }

    await batch.commit();
  }

  // Replace all products with new data (useful for API sync)
  Future<void> replaceAllProducts(List<Product> products) async {
    final db = await database;
    final batch = db.batch();

    // Clear existing products
    batch.delete('produtos');

    // Insert new products
    for (final product in products) {
      batch.insert('produtos', product.toMap());
    }

    await batch.commit();
  }
}
