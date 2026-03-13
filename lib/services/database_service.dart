import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../models/watch_history.dart';

class DatabaseService {
  static Database? _database;
  static const String _dbName = 'iptv_app.db';
  static const int _dbVersion = 1;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE watch_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        content_id TEXT NOT NULL,
        content_type TEXT NOT NULL,
        title TEXT NOT NULL,
        poster_url TEXT DEFAULT '',
        progress_seconds REAL DEFAULT 0,
        total_duration_seconds REAL DEFAULT 0,
        watched_at TEXT NOT NULL,
        stream_url TEXT DEFAULT '',
        category_name TEXT DEFAULT '',
        extra_data TEXT DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        content_id TEXT NOT NULL,
        content_type TEXT NOT NULL,
        title TEXT NOT NULL,
        poster_url TEXT DEFAULT '',
        added_at TEXT NOT NULL,
        category_name TEXT DEFAULT '',
        UNIQUE(content_id, content_type)
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_history_content ON watch_history(content_id, content_type)
    ''');

    await db.execute('''
      CREATE INDEX idx_history_watched ON watch_history(watched_at DESC)
    ''');

    await db.execute('''
      CREATE INDEX idx_favorites_type ON favorites(content_type)
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle future schema migrations here
  }

  // Watch History
  Future<void> addToHistory(WatchHistoryItem item) async {
    final db = await database;
    // Remove existing entry for same content to avoid duplicates
    await db.delete(
      'watch_history',
      where: 'content_id = ? AND content_type = ?',
      whereArgs: [item.contentId, item.contentType],
    );
    await db.insert('watch_history', item.toMap());
  }

  Future<void> updateProgress(
    String contentId,
    String contentType,
    double progressSeconds,
    double totalDurationSeconds,
  ) async {
    final db = await database;
    final existing = await db.query(
      'watch_history',
      where: 'content_id = ? AND content_type = ?',
      whereArgs: [contentId, contentType],
    );

    if (existing.isNotEmpty) {
      await db.update(
        'watch_history',
        {
          'progress_seconds': progressSeconds,
          'total_duration_seconds': totalDurationSeconds,
          'watched_at': DateTime.now().toIso8601String(),
        },
        where: 'content_id = ? AND content_type = ?',
        whereArgs: [contentId, contentType],
      );
    }
  }

  Future<List<WatchHistoryItem>> getWatchHistory({int limit = 50}) async {
    final db = await database;
    final results = await db.query(
      'watch_history',
      orderBy: 'watched_at DESC',
      limit: limit,
    );
    return results.map((map) => WatchHistoryItem.fromMap(map)).toList();
  }

  Future<List<WatchHistoryItem>> getContinueWatching({int limit = 20}) async {
    final db = await database;
    final results = await db.query(
      'watch_history',
      where: 'progress_seconds > 10 AND (progress_seconds / total_duration_seconds) < 0.95 AND total_duration_seconds > 0',
      orderBy: 'watched_at DESC',
      limit: limit,
    );
    return results.map((map) => WatchHistoryItem.fromMap(map)).toList();
  }

  Future<WatchHistoryItem?> getHistoryItem(String contentId, String contentType) async {
    final db = await database;
    final results = await db.query(
      'watch_history',
      where: 'content_id = ? AND content_type = ?',
      whereArgs: [contentId, contentType],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return WatchHistoryItem.fromMap(results.first);
  }

  Future<void> clearHistory() async {
    final db = await database;
    await db.delete('watch_history');
  }

  Future<void> removeFromHistory(int id) async {
    final db = await database;
    await db.delete('watch_history', where: 'id = ?', whereArgs: [id]);
  }

  // Favorites
  Future<void> addToFavorites(FavoriteItem item) async {
    final db = await database;
    await db.insert(
      'favorites',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeFromFavorites(String contentId, String contentType) async {
    final db = await database;
    await db.delete(
      'favorites',
      where: 'content_id = ? AND content_type = ?',
      whereArgs: [contentId, contentType],
    );
  }

  Future<bool> isFavorite(String contentId, String contentType) async {
    final db = await database;
    final results = await db.query(
      'favorites',
      where: 'content_id = ? AND content_type = ?',
      whereArgs: [contentId, contentType],
      limit: 1,
    );
    return results.isNotEmpty;
  }

  Future<List<FavoriteItem>> getFavorites({String? contentType}) async {
    final db = await database;
    final results = await db.query(
      'favorites',
      where: contentType != null ? 'content_type = ?' : null,
      whereArgs: contentType != null ? [contentType] : null,
      orderBy: 'added_at DESC',
    );
    return results.map((map) => FavoriteItem.fromMap(map)).toList();
  }

  Future<List<FavoriteItem>> getFavoriteChannels() => getFavorites(contentType: 'live');
  Future<List<FavoriteItem>> getFavoriteMovies() => getFavorites(contentType: 'vod');
  Future<List<FavoriteItem>> getFavoriteSeries() => getFavorites(contentType: 'series');

  // Settings
  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final results = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return results.first['value'] as String?;
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
