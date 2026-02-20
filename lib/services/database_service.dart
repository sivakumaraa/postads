import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:postgres/postgres.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _sqliteDb;
  Connection? _postgresConnection;
  bool _isOnline = false;

  // Getters
  Database get sqliteDb => _sqliteDb!;
  bool get isOnline => _isOnline;

  // Initialize SQLite database
  Future<void> initSQLite() async {
    if (_sqliteDb != null) return;

    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'postads.db');

    _sqliteDb = await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // Create SQLite tables
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        email TEXT UNIQUE NOT NULL,
        phone TEXT,
        created_at TEXT,
        updated_at TEXT,
        synced_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        parent_id INTEGER,
        created_at TEXT,
        synced_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE ads (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL,
        category_id INTEGER,
        user_id INTEGER,
        location TEXT,
        images TEXT,
        status TEXT DEFAULT 'active',
        is_featured INTEGER DEFAULT 0,
        view_count INTEGER DEFAULT 0,
        created_at TEXT,
        updated_at TEXT,
        synced_at TEXT,
        FOREIGN KEY (category_id) REFERENCES categories (id),
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        table_name TEXT NOT NULL,
        record_id INTEGER NOT NULL,
        action TEXT NOT NULL,
        data TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Insert default categories
    await _insertDefaultCategories(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades
  }

  Future<void> _insertDefaultCategories(Database db) async {
    final categories = [
      {'name': 'Electronics', 'description': 'Electronic devices and accessories'},
      {'name': 'Vehicles', 'description': 'Cars, motorcycles, and other vehicles'},
      {'name': 'Real Estate', 'description': 'Properties for rent and sale'},
      {'name': 'Jobs', 'description': 'Job opportunities and services'},
      {'name': 'Services', 'description': 'Various services offered'},
      {'name': 'Fashion', 'description': 'Clothing, shoes, and accessories'},
      {'name': 'Home & Garden', 'description': 'Furniture and home items'},
      {'name': 'Sports & Hobbies', 'description': 'Sports equipment and hobby items'},
      {'name': 'Books & Media', 'description': 'Books, movies, and music'},
      {'name': 'Other', 'description': 'Miscellaneous items'},
    ];

    for (final category in categories) {
      await db.insert('categories', {
        ...category,
        'created_at': DateTime.now().toIso8601String(),
        'synced_at': DateTime.now().toIso8601String(),
      });
    }
  }

  // Connect to PostgreSQL
  Future<bool> connectToPostgreSQL({
    required String host,
    required int port,
    required String database,
    required String username,
    required String password,
  }) async {
    try {
      _postgresConnection = await Connection.open(
        Endpoint(
          host: host,
          port: port,
          database: database,
          username: username,
          password: password,
        ),
      );
      
      // Test connection
      await _postgresConnection!.execute('SELECT 1');
      _isOnline = true;
      return true;
    } catch (e) {
      _isOnline = false;
      print('PostgreSQL connection failed: $e');
      return false;
    }
  }

  // Disconnect from PostgreSQL
  Future<void> disconnectPostgreSQL() async {
    if (_postgresConnection != null) {
      await _postgresConnection!.close();
      _postgresConnection = null;
      _isOnline = false;
    }
  }

  // Check online status
  Future<bool> checkOnlineStatus() async {
    try {
      if (_postgresConnection == null) return false;
      await _postgresConnection!.execute('SELECT 1');
      _isOnline = true;
      return true;
    } catch (e) {
      _isOnline = false;
      return false;
    }
  }

  // Sync operations
  Future<void> addToSyncQueue({
    required String tableName,
    required int recordId,
    required String action,
    required Map<String, dynamic> data,
  }) async {
    await _sqliteDb!.insert('sync_queue', {
      'table_name': tableName,
      'record_id': recordId,
      'action': action,
      'data': data.toString(),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getSyncQueue() async {
    return await _sqliteDb!.query('sync_queue', orderBy: 'created_at');
  }

  Future<void> removeFromSyncQueue(int id) async {
    await _sqliteDb!.delete('sync_queue', where: 'id = ?', whereArgs: [id]);
  }

  // PostgreSQL operations
  Future<List<Map<String, dynamic>>> queryPostgreSQL(String query, [List<dynamic>? parameters]) async {
    if (!_isOnline || _postgresConnection == null) {
      throw Exception('Not connected to PostgreSQL');
    }
    
    final result = await _postgresConnection!.execute(query, parameters: parameters);
    return result.map((row) => row.toColumnMap()).toList();
  }

  Future<int> insertPostgreSQL(String table, Map<String, dynamic> data) async {
    if (!_isOnline || _postgresConnection == null) {
      throw Exception('Not connected to PostgreSQL');
    }

    final columns = data.keys.join(', ');
    final placeholders = List.filled(data.length, '?').join(', ');
    final values = data.values.toList();

    final query = 'INSERT INTO $table ($columns) VALUES ($placeholders) RETURNING id';
    final result = await _postgresConnection!.execute(query, parameters: values);
    return result.first[0] as int;
  }

  Future<void> updatePostgreSQL(String table, Map<String, dynamic> data, String where, List<dynamic> whereArgs) async {
    if (!_isOnline || _postgresConnection == null) {
      throw Exception('Not connected to PostgreSQL');
    }

    final setClause = data.keys.map((key) => '$key = ?').join(', ');
    final values = [...data.values, ...whereArgs];

    final query = 'UPDATE $table SET $setClause WHERE $where';
    await _postgresConnection!.execute(query, parameters: values);
  }

  Future<void> deletePostgreSQL(String table, String where, List<dynamic> whereArgs) async {
    if (!_isOnline || _postgresConnection == null) {
      throw Exception('Not connected to PostgreSQL');
    }

    final query = 'DELETE FROM $table WHERE $where';
    await _postgresConnection!.execute(query, parameters: whereArgs);
  }

  // Close all connections
  Future<void> close() async {
    await _sqliteDb?.close();
    await disconnectPostgreSQL();
  }
}
