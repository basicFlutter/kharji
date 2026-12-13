import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../models/expense_model.dart';

/// SQLite datasource managing the `expenses` table.
class ExpenseLocalDatasource {
  static const String _dbName = 'voice_expense.db';
  static const String _tableName = 'expenses';
  static const int _dbVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, _dbName);
    return openDatabase(
      dbPath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            amount INTEGER NOT NULL,
            category TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  /// Fetches all expenses ordered by newest first.
  Future<List<ExpenseModel>> getExpenses() async {
    final db = await database;
    final rows = await db.query(
      _tableName,
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(ExpenseModel.fromDbMap).toList();
  }

  /// Inserts [models] inside a single transaction and returns saved models.
  Future<List<ExpenseModel>> insertExpenses(List<ExpenseModel> models) async {
    final db = await database;
    return db.transaction((txn) async {
      final inserted = <ExpenseModel>[];
      for (final model in models) {
        final map = model.toDbMap()..remove('id');
        final id = await txn.insert(_tableName, map);
        inserted.add(
          ExpenseModel(
            id: id,
            title: model.title,
            amount: model.amount,
            category: model.category,
            createdAt: model.createdAt,
          ),
        );
      }
      return inserted;
    });
  }

  /// Deletes the row matching [id].
  Future<void> deleteExpense(int id) async {
    final db = await database;
    await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

