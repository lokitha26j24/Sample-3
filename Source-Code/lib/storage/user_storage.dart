import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/user_account.dart';

class StoredUserRecord {
  const StoredUserRecord({
    required this.user,
    required this.normalizedPhone,
    required this.passwordHash,
  });

  final UserAccount user;
  final String normalizedPhone;
  final String passwordHash;
}

abstract interface class UserStorage {
  Future<void> insertUser(StoredUserRecord record);
  Future<void> updateUser(UserAccount user, String normalizedPhone);
  Future<StoredUserRecord?> findByUsername(String normalizedUsername);
  Future<bool> existsByUsername(String normalizedUsername);
  Future<bool> existsByEmail(String normalizedEmail);
  Future<bool> existsByPhone(String normalizedPhone);
  Future<void> clear();
}

/// Persistent SQLite implementation for Android and mobile platforms.
class SqliteUserStorage implements UserStorage {
  SqliteUserStorage({this.databaseName = 'servora.db'});

  static const String _tableName = 'users';
  final String databaseName;
  Database? _database;

  Future<Database> _getDatabase() async {
    final existing = _database;
    if (existing != null) return existing;

    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, databaseName);

    final db = await openDatabase(
      fullPath,
      version: 1,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            username TEXT NOT NULL,
            username_normalized TEXT NOT NULL UNIQUE,
            email TEXT NOT NULL,
            email_normalized TEXT NOT NULL UNIQUE,
            phone TEXT NOT NULL,
            phone_normalized TEXT NOT NULL UNIQUE,
            password_hash TEXT NOT NULL,
            created_at INTEGER NOT NULL
          )
        ''');
      },
    );

    _database = db;
    return db;
  }

  @override
  Future<void> insertUser(StoredUserRecord record) async {
    final db = await _getDatabase();
    await db.insert(_tableName, {
      'name': record.user.name,
      'username': record.user.username,
      'username_normalized': record.user.username.toLowerCase(),
      'email': record.user.email,
      'email_normalized': record.user.email.toLowerCase(),
      'phone': record.user.phone,
      'phone_normalized': record.normalizedPhone,
      'password_hash': record.passwordHash,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.abort);
  }

  @override
  Future<void> updateUser(UserAccount user, String normalizedPhone) async {
    final db = await _getDatabase();
    await db.update(
      _tableName,
      {
        'name': user.name,
        'email': user.email,
        'email_normalized': user.email.toLowerCase(),
        'phone': user.phone,
        'phone_normalized': normalizedPhone,
      },
      where: 'username_normalized = ?',
      whereArgs: [user.username.toLowerCase()],
    );
  }

  @override
  Future<StoredUserRecord?> findByUsername(String normalizedUsername) async {
    final db = await _getDatabase();
    final rows = await db.query(
      _tableName,
      where: 'username_normalized = ?',
      whereArgs: [normalizedUsername],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final row = rows.first;
    return StoredUserRecord(
      user: UserAccount(
        name: row['name']! as String,
        username: row['username']! as String,
        email: row['email']! as String,
        phone: row['phone']! as String,
      ),
      normalizedPhone: row['phone_normalized']! as String,
      passwordHash: row['password_hash']! as String,
    );
  }

  @override
  Future<bool> existsByUsername(String normalizedUsername) async {
    final db = await _getDatabase();
    final rows = await db.query(
      _tableName,
      columns: ['id'],
      where: 'username_normalized = ?',
      whereArgs: [normalizedUsername],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  @override
  Future<bool> existsByEmail(String normalizedEmail) async {
    final db = await _getDatabase();
    final rows = await db.query(
      _tableName,
      columns: ['id'],
      where: 'email_normalized = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  @override
  Future<bool> existsByPhone(String normalizedPhone) async {
    final db = await _getDatabase();
    final rows = await db.query(
      _tableName,
      columns: ['id'],
      where: 'phone_normalized = ?',
      whereArgs: [normalizedPhone],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  @override
  Future<void> clear() async {
    final db = await _getDatabase();
    await db.delete(_tableName);
  }

  Future<void> close() async {
    final existing = _database;
    _database = null;
    await existing?.close();
  }
}

/// Lightweight in-memory storage used in automated tests.
class InMemoryUserStorage implements UserStorage {
  final Map<String, StoredUserRecord> _byUsername = {};
  final Set<String> _emails = {};
  final Set<String> _phones = {};

  @override
  Future<void> insertUser(StoredUserRecord record) async {
    final usernameKey = record.user.username.toLowerCase();
    final emailKey = record.user.email.toLowerCase();
    _byUsername[usernameKey] = record;
    _emails.add(emailKey);
    _phones.add(record.normalizedPhone);
  }

  @override
  Future<void> updateUser(UserAccount user, String normalizedPhone) async {
    final usernameKey = user.username.toLowerCase();
    final existing = _byUsername[usernameKey];
    if (existing == null) return;

    _emails.remove(existing.user.email.toLowerCase());
    _phones.remove(existing.normalizedPhone);

    _byUsername[usernameKey] = StoredUserRecord(
      user: user,
      normalizedPhone: normalizedPhone,
      passwordHash: existing.passwordHash,
    );
    _emails.add(user.email.toLowerCase());
    _phones.add(normalizedPhone);
  }

  @override
  Future<StoredUserRecord?> findByUsername(String normalizedUsername) async {
    return _byUsername[normalizedUsername];
  }

  @override
  Future<bool> existsByUsername(String normalizedUsername) async {
    return _byUsername.containsKey(normalizedUsername);
  }

  @override
  Future<bool> existsByEmail(String normalizedEmail) async {
    return _emails.contains(normalizedEmail);
  }

  @override
  Future<bool> existsByPhone(String normalizedPhone) async {
    return _phones.contains(normalizedPhone);
  }

  @override
  Future<void> clear() async {
    _byUsername.clear();
    _emails.clear();
    _phones.clear();
  }
}
