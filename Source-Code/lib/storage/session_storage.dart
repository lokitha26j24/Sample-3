import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class SessionRecord {
  const SessionRecord({
    required this.usernameNormalized,
    required this.tokenHash,
    required this.createdAt,
    required this.expiresAt,
  });

  final String usernameNormalized;
  final String tokenHash;
  final int createdAt;
  final int expiresAt;

  bool isExpired({DateTime? now}) {
    final currentMillis = (now ?? DateTime.now()).millisecondsSinceEpoch;
    return currentMillis >= expiresAt;
  }
}

abstract interface class SessionStorage {
  Future<void> saveSession(SessionRecord session);
  Future<SessionRecord?> readSession();
  Future<void> clearSession();
}

/// Persistent SQLite session store kept in its own database to avoid altering
/// the existing user table schema.
class SqliteSessionStorage implements SessionStorage {
  SqliteSessionStorage({this.databaseName = 'servora_session.db'});

  static const String _tableName = 'active_session';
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
            id INTEGER PRIMARY KEY CHECK (id = 1),
            username_normalized TEXT NOT NULL,
            token_hash TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            expires_at INTEGER NOT NULL
          )
        ''');
      },
    );

    _database = db;
    return db;
  }

  @override
  Future<void> saveSession(SessionRecord session) async {
    final db = await _getDatabase();
    await db.insert(_tableName, {
      'id': 1,
      'username_normalized': session.usernameNormalized,
      'token_hash': session.tokenHash,
      'created_at': session.createdAt,
      'expires_at': session.expiresAt,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<SessionRecord?> readSession() async {
    final db = await _getDatabase();
    final rows = await db.query(_tableName, where: 'id = 1', limit: 1);
    if (rows.isEmpty) return null;

    final row = rows.first;
    return SessionRecord(
      usernameNormalized: row['username_normalized']! as String,
      tokenHash: row['token_hash']! as String,
      createdAt: row['created_at']! as int,
      expiresAt: row['expires_at']! as int,
    );
  }

  @override
  Future<void> clearSession() async {
    final db = await _getDatabase();
    await db.delete(_tableName);
  }

  Future<void> close() async {
    final existing = _database;
    _database = null;
    await existing?.close();
  }
}

/// Lightweight in-memory session store used in automated tests.
class InMemorySessionStorage implements SessionStorage {
  SessionRecord? _session;

  @override
  Future<void> saveSession(SessionRecord session) async {
    _session = session;
  }

  @override
  Future<SessionRecord?> readSession() async {
    return _session;
  }

  @override
  Future<void> clearSession() async {
    _session = null;
  }
}
