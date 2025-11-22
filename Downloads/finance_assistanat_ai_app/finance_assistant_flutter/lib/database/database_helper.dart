import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:path/path.dart';
import '../models/transaction.dart';
import '../models/subscription.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static sqflite.Database? _database;

  DatabaseHelper._init();

  Future<sqflite.Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('finance.db');
    return _database!;
  }

  Future<sqflite.Database> _initDB(String filePath) async {
    final dbPath = await sqflite.getDatabasesPath();
    final path = join(dbPath, filePath);

    return await sqflite.openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(sqflite.Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        date INTEGER NOT NULL,
        type TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE subscriptions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        monthlyCost REAL NOT NULL,
        nextPaymentDate INTEGER NOT NULL,
        category TEXT NOT NULL
      )
    ''');
  }

  // Transactions
  Future<int> insertTransaction(Transaction transaction) async {
    final db = await database;
    return await db.insert('transactions', transaction.toMap());
  }

  Future<List<Transaction>> getAllTransactions() async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      orderBy: 'date DESC',
    );
    return maps.map((map) => Transaction.fromMap(map as Map<String, dynamic>)).toList();
  }

  Future<List<Transaction>> getTransactionsByType(TransactionType type) async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      where: 'type = ?',
      whereArgs: [type == TransactionType.income ? 'income' : 'expense'],
      orderBy: 'date DESC',
    );
    return maps.map((map) => Transaction.fromMap(map as Map<String, dynamic>)).toList();
  }

  Future<double> getTotalExpenses(DateTime start, DateTime end) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT SUM(amount) as total
      FROM transactions
      WHERE type = 'expense' AND date >= ? AND date <= ?
    ''', [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch]);
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> getTotalIncome(DateTime start, DateTime end) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT SUM(amount) as total
      FROM transactions
      WHERE type = 'income' AND date >= ? AND date <= ?
    ''', [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch]);
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<void> deleteTransaction(int id) async {
    final db = await database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> insertTransactions(List<Transaction> transactions) async {
    final db = await database;
    final batch = db.batch();
    for (var transaction in transactions) {
      batch.insert('transactions', transaction.toMap());
    }
    await batch.commit(noResult: true);
  }

  // Subscriptions
  Future<int> insertSubscription(Subscription subscription) async {
    final db = await database;
    return await db.insert('subscriptions', subscription.toMap());
  }

  Future<List<Subscription>> getAllSubscriptions() async {
    final db = await database;
    final maps = await db.query(
      'subscriptions',
      orderBy: 'nextPaymentDate ASC',
    );
    return maps.map((map) => Subscription.fromMap(map as Map<String, dynamic>)).toList();
  }

  Future<double> getTotalMonthlyCost() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT SUM(monthlyCost) as total FROM subscriptions
    ''');
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<void> deleteSubscription(int id) async {
    final db = await database;
    await db.delete('subscriptions', where: 'id = ?', whereArgs: [id]);
  }
}

