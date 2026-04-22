import 'dart:async';
import 'package:drop_to_knowledge/core/errors/exceptions.dart';
import 'package:drop_to_knowledge/core/errors/failures.dart';
import 'package:drop_to_knowledge/data/datasources/local/inbox_local_datasource.dart';
import 'package:drop_to_knowledge/data/models/inbox_item_model.dart';
import 'package:drop_to_knowledge/domain/entities/inbox_item.dart';
import 'package:drop_to_knowledge/domain/enums/item_type.dart';
import 'package:drop_to_knowledge/domain/repositories/inbox_repository.dart';

/// Concrete [InboxRepository] backed by SQLite via [InboxLocalDatasource].
///
/// Catches [AppException]s from the datasource and re-throws them as
/// [Failure]s so no raw exceptions escape the Data layer.
class InboxRepositoryImpl implements InboxRepository {
  InboxRepositoryImpl(this._datasource);

  final InboxLocalDatasource _datasource;

  // ── Read ──────────────────────────────────────────────────────────────────

  @override
  Future<List<InboxItem>> getAllItems() async {
    try {
      final models = await _datasource.getAllItems();
      return models.map((m) => m.toEntity()).toList();
    } on AppException catch (e) {
      throw Failure.fromException(e);
    }
  }

  @override
  Future<List<InboxItem>> getItemsByType(ItemType type) async {
    try {
      final models = await _datasource.getItemsByType(type);
      return models.map((m) => m.toEntity()).toList();
    } on AppException catch (e) {
      throw Failure.fromException(e);
    }
  }

  @override
  Future<List<InboxItem>> searchItems(String query) async {
    if (query.trim().isEmpty) return getAllItems();
    try {
      final models = await _datasource.searchItems(query.trim());
      return models.map((m) => m.toEntity()).toList();
    } on AppException catch (e) {
      throw Failure.fromException(e);
    }
  }

  @override
  Future<InboxItem?> getItemById(String id) async {
    try {
      final model = await _datasource.getItemById(id);
      return model?.toEntity();
    } on AppException catch (e) {
      throw Failure.fromException(e);
    }
  }

  // ── Write ─────────────────────────────────────────────────────────────────

  @override
  Future<void> addItem(InboxItem item) async {
    try {
      await _datasource.insertItem(InboxItemModel.fromEntity(item));
    } on AppException catch (e) {
      throw Failure.fromException(e);
    }
  }

  @override
  Future<void> updateItem(InboxItem item) async {
    try {
      final updated = item.copyWith(updatedAt: DateTime.now());
      await _datasource.updateItem(InboxItemModel.fromEntity(updated));
    } on AppException catch (e) {
      throw Failure.fromException(e);
    }
  }

  // ── Delete ────────────────────────────────────────────────────────────────

  @override
  Future<void> deleteItem(String id) async {
    try {
      await _datasource.deleteItem(id);
    } on AppException catch (e) {
      throw Failure.fromException(e);
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      await _datasource.clearAll();
    } on AppException catch (e) {
      throw Failure.fromException(e);
    }
  }

  // ── Stream ────────────────────────────────────────────────────────────────

  @override
  Stream<List<InboxItem>> watchAllItems() {
    // Re-fetch the full list whenever the underlying table changes.
    return _datasource.onChange.asyncMap((_) => getAllItems());
  }
}
