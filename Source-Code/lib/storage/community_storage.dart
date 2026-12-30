import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/community_post.dart';

abstract interface class CommunityStorage {
  Future<void> insertPost(CommunityPost post);
  Future<List<CommunityPost>> getPosts();
  Future<void> clear();
}

/// Persistent SQLite storage for community discussion posts.
class SqliteCommunityStorage implements CommunityStorage {
  SqliteCommunityStorage({this.databaseName = 'servora_community.db'});

  static const String _tableName = 'community_posts';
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
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            author_name TEXT NOT NULL,
            author_role TEXT NOT NULL,
            category TEXT NOT NULL,
            posted_date TEXT NOT NULL,
            replies_count INTEGER NOT NULL,
            created_at INTEGER NOT NULL
          )
        ''');
      },
    );

    _database = db;
    return db;
  }

  @override
  Future<void> insertPost(CommunityPost post) async {
    final db = await _getDatabase();
    await db.insert(_tableName, {
      'id': post.id,
      'title': post.title,
      'content': post.content,
      'author_name': post.authorName,
      'author_role': post.authorRole,
      'category': post.category,
      'posted_date': post.postedDate,
      'replies_count': post.repliesCount,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<List<CommunityPost>> getPosts() async {
    final db = await _getDatabase();
    final rows = await db.query(_tableName, orderBy: 'created_at DESC');
    return rows
        .map(
          (row) => CommunityPost(
            id: row['id']! as String,
            title: row['title']! as String,
            content: row['content']! as String,
            authorName: row['author_name']! as String,
            authorRole: row['author_role']! as String,
            category: row['category']! as String,
            postedDate: row['posted_date']! as String,
            repliesCount: row['replies_count']! as int,
          ),
        )
        .toList();
  }

  @override
  Future<void> clear() async {
    final db = await _getDatabase();
    await db.delete(_tableName);
  }
}

/// Lightweight in-memory storage used in automated tests.
class InMemoryCommunityStorage implements CommunityStorage {
  final List<CommunityPost> _posts = [];

  @override
  Future<void> insertPost(CommunityPost post) async {
    _posts.insert(0, post);
  }

  @override
  Future<List<CommunityPost>> getPosts() async {
    return List.unmodifiable(_posts);
  }

  @override
  Future<void> clear() async {
    _posts.clear();
  }
}
