import 'package:drop_to_knowledge/domain/entities/inbox_item.dart';
import 'package:drop_to_knowledge/domain/enums/item_type.dart';

/// Contract for all inbox CRUD operations.
///
/// Implementations live in the Data layer. The Application and Domain
/// layers depend only on this interface, never on a concrete class.
abstract interface class InboxRepository {
  // ── Read ─────────────────────────────────────────────────────────────────

  /// Returns all inbox items sorted by [InboxItem.createdAt] descending.
  Future<List<InboxItem>> getAllItems();

  /// Returns items filtered by [type], sorted by date descending.
  Future<List<InboxItem>> getItemsByType(ItemType type);

  /// Full-text search across [InboxItem.title], [InboxItem.url] and
  /// [InboxItem.content]. Case-insensitive, sorted by relevance then date.
  Future<List<InboxItem>> searchItems(String query);

  /// Returns a single item by [id], or `null` when not found.
  Future<InboxItem?> getItemById(String id);

  // ── Write ─────────────────────────────────────────────────────────────────

  /// Inserts a new item. Throws [DatabaseException] on conflict.
  Future<void> addItem(InboxItem item);

  /// Updates an existing item. Only mutates [InboxItem.tags],
  /// [InboxItem.comment], [InboxItem.isVaultSynced] and [InboxItem.updatedAt].
  Future<void> updateItem(InboxItem item);

  // ── Delete ────────────────────────────────────────────────────────────────

  /// Deletes the item with [id]. No-op if not found.
  Future<void> deleteItem(String id);

  /// Removes all items from the inbox. Irreversible.
  Future<void> clearAll();

  // ── Streams ───────────────────────────────────────────────────────────────

  /// Emits the full item list whenever the database changes.
  Stream<List<InboxItem>> watchAllItems();
}
