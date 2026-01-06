import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/expense_item.dart';
import '../models/custom_field.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<void> deleteAll() async {
    final db = await instance.database;
    await db.delete('expense_items');
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('financial_tracker_v2.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expense_items (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL
      )
    ''');

    // ADICIONADA COLUNA interest_rate
    await db.execute('''
      CREATE TABLE custom_fields (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        expense_item_id TEXT NOT NULL,
        key TEXT NOT NULL,
        value TEXT NOT NULL,
        type TEXT NOT NULL,
        recurrence_period INTEGER NOT NULL,
        recurrence_unit TEXT NOT NULL,
        interest_rate REAL NOT NULL DEFAULT 0.0, 
        date TEXT NOT NULL,
        FOREIGN KEY (expense_item_id) REFERENCES expense_items (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> insertItem(ExpenseItem item) async {
    final db = await instance.database;
    await db.insert('expense_items', item.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    await db.delete('custom_fields', where: 'expense_item_id = ?', whereArgs: [item.id]);
    for (var field in item.customFields) {
      await db.insert('custom_fields', field.toMap(item.id));
    }
  }

  Future<void> updateItem(ExpenseItem item) async {
    await insertItem(item);
  }

  Future<List<ExpenseItem>> getAllItems() async {
    final db = await instance.database;
    final itemMaps = await db.query('expense_items');
    List<ExpenseItem> items = [];

    for (var map in itemMaps) {
      final item = ExpenseItem.fromMap(map);
      final fieldMaps = await db.query('custom_fields', where: 'expense_item_id = ?', whereArgs: [item.id]);
      item.customFields = fieldMaps.map((fMap) => CustomField.fromMap(fMap)).toList();
      items.add(item);
    }
    return items;
  }
}