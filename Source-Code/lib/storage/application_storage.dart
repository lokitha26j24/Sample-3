import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/service_application.dart';

abstract interface class ApplicationStorage {
  Future<void> insertApplication(ServiceApplication application);
  Future<List<ServiceApplication>> getAllApplications();
  Future<ServiceApplication?> findByReferenceNumber(String referenceNumber);
  Future<void> clear();
}

/// Persistent SQLite storage for submitted citizen applications.
class SqliteApplicationStorage implements ApplicationStorage {
  SqliteApplicationStorage({this.databaseName = 'servora_applications.db'});

  static const String _tableName = 'applications';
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
            reference_number TEXT PRIMARY KEY,
            service_id TEXT NOT NULL,
            service_title TEXT NOT NULL,
            applicant_name TEXT NOT NULL,
            date_of_birth TEXT NOT NULL,
            email TEXT NOT NULL,
            phone TEXT NOT NULL,
            address TEXT NOT NULL,
            notes TEXT,
            status TEXT NOT NULL,
            submitted_at INTEGER NOT NULL
          )
        ''');
      },
    );

    _database = db;
    return db;
  }

  @override
  Future<void> insertApplication(ServiceApplication application) async {
    final db = await _getDatabase();
    await db.insert(_tableName, {
      'reference_number': application.referenceNumber,
      'service_id': application.serviceId,
      'service_title': application.serviceTitle,
      'applicant_name': application.applicantName,
      'date_of_birth': application.dateOfBirth,
      'email': application.email,
      'phone': application.phone,
      'address': application.address,
      'notes': application.notes,
      'status': application.status,
      'submitted_at': application.submittedAt,
    }, conflictAlgorithm: ConflictAlgorithm.abort);
  }

  @override
  Future<List<ServiceApplication>> getAllApplications() async {
    final db = await _getDatabase();
    final rows = await db.query(_tableName, orderBy: 'submitted_at DESC');
    return rows.map(_fromRow).toList();
  }

  @override
  Future<ServiceApplication?> findByReferenceNumber(
    String referenceNumber,
  ) async {
    final db = await _getDatabase();
    final rows = await db.query(
      _tableName,
      where: 'reference_number = ?',
      whereArgs: [referenceNumber],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  @override
  Future<void> clear() async {
    final db = await _getDatabase();
    await db.delete(_tableName);
  }

  ServiceApplication _fromRow(Map<String, Object?> row) {
    return ServiceApplication(
      referenceNumber: row['reference_number']! as String,
      serviceId: row['service_id']! as String,
      serviceTitle: row['service_title']! as String,
      applicantName: row['applicant_name']! as String,
      dateOfBirth: row['date_of_birth']! as String,
      email: row['email']! as String,
      phone: row['phone']! as String,
      address: row['address']! as String,
      notes: row['notes'] as String?,
      status: row['status']! as String,
      submittedAt: row['submitted_at']! as int,
    );
  }
}

/// Lightweight in-memory storage used in automated tests.
class InMemoryApplicationStorage implements ApplicationStorage {
  final List<ServiceApplication> _items = [];

  @override
  Future<void> insertApplication(ServiceApplication application) async {
    _items.insert(0, application);
  }

  @override
  Future<List<ServiceApplication>> getAllApplications() async {
    return List.unmodifiable(_items);
  }

  @override
  Future<ServiceApplication?> findByReferenceNumber(
    String referenceNumber,
  ) async {
    for (final item in _items) {
      if (item.referenceNumber == referenceNumber) return item;
    }
    return null;
  }

  @override
  Future<void> clear() async {
    _items.clear();
  }
}
