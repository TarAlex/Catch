import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:drop_to_knowledge/core/constants/app_constants.dart';

/// Singleton that owns the SQLite [Database] instance.
///
/// All data sources that need the DB go through this class.
/// Migrations are handled via [_migrate].
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  // ── Public accessor ──────────────────────────────────────────────────────

  /// Returns the open database, initialising it if needed.
  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  // ── Initialisation ────────────────────────────────────────────────────────

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    final path = p.join(dir, AppConstants.databaseName);

    return openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _create,
      onUpgrade: _migrate,
      // Enable WAL mode for better concurrent read performance.
      onOpen: (db) => db.execute('PRAGMA journal_mode = WAL;'),
    );
  }

  // ── Schema ────────────────────────────────────────────────────────────────

  static const String _createInboxItems = '''
    CREATE TABLE IF NOT EXISTS inbox_items (
      id                 TEXT    PRIMARY KEY NOT NULL,
      type               TEXT    NOT NULL,
      title              TEXT    NOT NULL,
      content            TEXT,
      url                TEXT,
      local_file_path    TEXT,
      mime_type          TEXT,
      original_file_name TEXT,
      file_size_bytes    INTEGER,
      tags               TEXT    NOT NULL DEFAULT '[]',
      comment            TEXT,
      is_vault_synced    INTEGER NOT NULL DEFAULT 0,
      metadata           TEXT    NOT NULL DEFAULT '{}',
      created_at         TEXT    NOT NULL,
      updated_at         TEXT    NOT NULL
    );
  ''';

  static const String _createIndexDate = '''
    CREATE INDEX IF NOT EXISTS idx_inbox_created
    ON inbox_items (created_at DESC);
  ''';

  static const String _createIndexType = '''
    CREATE INDEX IF NOT EXISTS idx_inbox_type
    ON inbox_items (type);
  ''';

  Future<void> _create(Database db, int version) async {
    await db.execute(_createInboxItems);
    await db.execute(_createIndexDate);
    await db.execute(_createIndexType);
  }

  // ── Migrations ────────────────────────────────────────────────────────────

  /// Add new migration cases as the schema evolves.
  ///
  /// Example for version 2:
  /// ```dart
  /// if (oldVersion < 2) {
  ///   await db.execute('ALTER TABLE inbox_items ADD COLUMN new_col TEXT;');
  /// }
  /// ```
  Future<void> _migrate(Database db, int oldVersion, int newVersion) async {
    // Version 1 is the initial schema — no migration needed.
    // Future migrations go here.
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Closes the database. Useful in tests.
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
