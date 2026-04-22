import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:drop_to_knowledge/core/errors/exceptions.dart';
import 'package:drop_to_knowledge/data/datasources/local/database_helper.dart';
import 'package:drop_to_knowledge/data/models/inbox_item_model.dart';
import 'package:drop_to_knowledge/domain/enums/item_type.dart';

/// All raw SQLite operations for the `inbox_items` table.
///
/// Returns [InboxItemModel] objects only — entity mapping happens one
/// layer up in the repository.
class InboxLocalDatasource {
  InboxLocalDatasource(this._dbHelper);

  final DatabaseHelper _dbHelper;

  static const String _table = 'inbox_items';

  // ── Internal change stream ────────────────────────────────────────────────

  // A broadcast controller lets the repository expose a reactive stream
  // without coupling to any particular reactive library.
  final _changeController = StreamController<void>.broadcast();

  /// Fires whenever the table is mutated (insert / update / delete / clear).
  Stream<void> get onChange => _changeController.stream;

  void _notifyChange() => _changeController.add(null);

  // ── Read ──────────────────────────────────────────────────────────────────

  Future<List<InboxItemModel>> getAllItems() async {
    try {
      final db = await _dbHelper.database;
      final rows = await db.query(
        _table,
        orderBy: 'created_at DESC',
      );
      return rows.map(InboxItemModel.fromMap).toList();
    } on DatabaseException catch (e) {
      throw DatabaseException('Failed to load inbox items.', cause: e);
    }
  }

  Future<List<InboxItemModel>> getItemsByType(ItemType type) async {
    try {
      final db = await _dbHelper.database;
      final rows = await db.query(
        _table,
        where: 'type = ?',
        whereArgs: [type.value],
        orderBy: 'created_at DESC',
      );
      return rows.map(InboxItemModel.fromMap).toList();
    } on DatabaseException catch (e) {
      throw DatabaseException('Failed to filter inbox items by type.', cause: e);
    }
  }

  /// Simple LIKE-based full-text search across title, url and content.
  ///
  /// For production-grade FTS, replace with SQLite FTS5:
  /// `CREATE VIRTUAL TABLE inbox_fts USING fts5(...)`.
  Future<List<InboxItemModel>> searchItems(String query) async {
    try {
      final db = await _dbHelper.database;
      final pattern = '%$query%';
      final rows = await db.query(
        _table,
        where: 'title LIKE ? OR url LIKE ? OR content LIKE ?',
        whereArgs: [pattern, pattern, pattern],
        orderBy: 'created_at DESC',
      );
      return rows.map(InboxItemModel.fromMap).toList();
    } on DatabaseException catch (e) {
      throw DatabaseException('Search failed.', cause: e);
    }
  }

  Future<InboxItemModel?> getItemById(String id) async {
    try {
      final db = await _dbHelper.database;
      final rows = await db.query(
        _table,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return InboxItemModel.fromMap(rows.first);
    } on DatabaseException catch (e) {
      throw DatabaseException('Failed to load item $id.', cause: e);
    }
  }

  // ── Write ─────────────────────────────────────────────────────────────────

  Future<void> insertItem(InboxItemModel model) async {
    try {
      final db = await _dbHelper.database;
      await db.insert(
        _table,
        model.toMap(),
        conflictAlgorithm: ConflictAlgorithm.fail,
      );
      _notifyChange();
    } on DatabaseException catch (e) {
      throw DatabaseException('Failed to insert item.', cause: e);
    }
  }

  Future<void> updateItem(InboxItemModel model) async {
    try {
      final db = await _dbHelper.database;
      await db.update(
        _table,
        model.toMap(),
        where: 'id = ?',
        whereArgs: [model.id],
      );
      _notifyChange();
    } on DatabaseException catch (e) {
      throw DatabaseException('Failed to update item ${model.id}.', cause: e);
    }
  }

  // ── Delete ────────────────────────────────────────────────────────────────

  Future<void> deleteItem(String id) async {
    try {
      final db = await _dbHelper.database;
      await db.delete(_table, where: 'id = ?', whereArgs: [id]);
      _notifyChange();
    } on DatabaseException catch (e) {
      throw DatabaseException('Failed to delete item $id.', cause: e);
    }
  }

  Future<void> clearAll() async {
    try {
      final db = await _dbHelper.database;
      await db.delete(_table);
      _notifyChange();
    } on DatabaseException catch (e) {
      throw DatabaseException('Failed to clear inbox.', cause: e);
    }
  }

  Future<void> dispose() async {
    await _changeController.close();
  }
}
