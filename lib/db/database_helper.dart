// database_helper.dart (di folder lib/db)

import 'package:sqflite/sqflite.dart' as sql;
import 'package:path/path.dart';
import '../models/transaction_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static sql.Database? _database;

  DatabaseHelper._init();

  // Nama Tabel
  static const String tableName = 'transactions';

  // Nama Kolom (Dibutuhkan oleh model)
  static const String columnId = '_id';
  static const String columnTitle = 'title';
  static const String columnType = 'type';
  static const String columnDate = 'date';
  static const String columnAmount = 'amount';

  // Gunakan sql.Database sebagai return type
  Future<sql.Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('transactions.db');
    return _database!;
  }

  // Gunakan sql.Database sebagai return type
  Future<sql.Database> _initDB(String filePath) async {
    // Perbaikan: Panggil fungsi getDatabasesPath() melalui alias 'sql'
    final dbPath = await sql.getDatabasesPath();

    // Fungsi join() berasal dari paket 'path/path.dart', yang diimpor tanpa alias,
    // jadi tidak perlu prefix.
    final path = join(dbPath, filePath);

    // Gunakan sql.openDatabase
    return await sql.openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  // Method untuk membuat tabel
  // Gunakan sql.Database sebagai tipe parameter
  Future _createDB(sql.Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const realType = 'REAL NOT NULL';
    const integerType = 'INTEGER NOT NULL';

    await db.execute('''
      CREATE TABLE $tableName ( 
        $columnId $idType, 
        $columnTitle $textType,
        $columnType $textType,
        $columnDate $integerType,
        $columnAmount $realType
      )
    ''');
  }

  // --- OPERASI CRUD (Create) ---
  Future<Transaction> create(Transaction transaction) async {
    final db = await instance.database; // db sekarang bertipe sql.Database
    final id = await db.insert(tableName, transaction.toJson());
    return transaction.copy(id: id);
  }

  // --- OPERASI CRUD (Read All) ---
  Future<List<Transaction>> readAllTransactions() async {
    final db = await instance.database;
    const orderBy = '$columnDate DESC';
    final result = await db.query(tableName, orderBy: orderBy);
    return result.map((json) => Transaction.fromJson(json)).toList();
  }

  // --- OPERASI CRUD (Update) ---
  Future<int> update(Transaction transaction) async {
    final db = await instance.database;
    return db.update(
      tableName,
      transaction.toJson(),
      where: '$columnId = ?',
      whereArgs: [transaction.id],
    );
  }

  // --- OPERASI CRUD (Delete) ---
  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete(
      tableName,
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}